import AppKit
import WebKit
import OSLog

@MainActor
enum CLIExporter {

    static func run(arguments: [String]) {
        let app = NSApplication.shared
        // Suppress dock icon but keep WindowServer connection for WKWebView
        app.setActivationPolicy(.accessory)

        let parsed: (input: URL, output: URL)
        do {
            parsed = try parseArguments(arguments)
        } catch {
            fputs("Error: \(error.localizedDescription)\n", stderr)
            fputs("Usage: MarkdownViewer export <input.md> -o <output.pdf>\n", stderr)
            exit(1)
        }

        Task {
            do {
                try await performExport(inputURL: parsed.input, outputURL: parsed.output)
                exit(0)
            } catch {
                fputs("Error: \(error.localizedDescription)\n", stderr)
                exit(1)
            }
        }

        // Run AppKit event loop — WKWebView requires it
        app.run()
    }

    // MARK: - Argument Parsing

    enum CLIError: LocalizedError {
        case missingInput
        case missingOutputFlag
        case missingOutputPath
        case inputNotFound(String)
        case unsupportedInputExtension(String)
        case outputNotPDF(String)

        var errorDescription: String? {
            switch self {
            case .missingInput:
                return "Missing input file"
            case .missingOutputFlag:
                return "Missing -o flag"
            case .missingOutputPath:
                return "Missing output path after -o"
            case .inputNotFound(let path):
                return "Input file not found: \(path)"
            case .unsupportedInputExtension(let ext):
                return "Unsupported input extension: .\(ext) (expected .md or .markdown)"
            case .outputNotPDF(let ext):
                return "Output file must have .pdf extension, got: .\(ext)"
            }
        }
    }

    nonisolated static func parseArguments(_ args: [String]) throws -> (input: URL, output: URL) {
        guard let inputPath = args.first else {
            throw CLIError.missingInput
        }

        let inputURL = URL(fileURLWithPath: inputPath).standardizedFileURL
        let ext = inputURL.pathExtension.lowercased()

        guard ext == "md" || ext == "markdown" else {
            throw CLIError.unsupportedInputExtension(ext)
        }

        guard FileManager.default.fileExists(atPath: inputURL.path) else {
            throw CLIError.inputNotFound(inputPath)
        }

        guard args.count >= 2, args[1] == "-o" else {
            throw CLIError.missingOutputFlag
        }

        guard args.count >= 3 else {
            throw CLIError.missingOutputPath
        }

        let outputURL = URL(fileURLWithPath: args[2]).standardizedFileURL

        guard outputURL.pathExtension.lowercased() == "pdf" else {
            throw CLIError.outputNotPDF(outputURL.pathExtension)
        }

        return (inputURL, outputURL)
    }

    // MARK: - Export

    private static func performExport(inputURL: URL, outputURL: URL) async throws {
        let markdown = try String(contentsOf: inputURL, encoding: .utf8)
        let converter = MarkdownConverter()
        let html = await converter.convert(markdown)
        let inputDir = inputURL.deletingLastPathComponent()
        let fullHTML = HTMLTemplate.wrap(html, baseURL: inputDir)

        // Temp file must be inside allowingReadAccessTo directory
        let tempFile = inputDir
            .appendingPathComponent(".mdview-\(UUID().uuidString).html")
        try fullHTML.write(to: tempFile, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempFile) }

        // WKWebView needs a window hierarchy for JS/SVG to render properly
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [],
            backing: .buffered,
            defer: false
        )
        let webView = WKWebView(frame: window.contentView!.bounds)
        window.contentView!.addSubview(webView)
        window.orderBack(nil)
        window.setIsVisible(false)

        // Set delegate BEFORE loading so we don't miss didFinish
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let delegate = CLINavigationDelegate(continuation: continuation)
            webView.navigationDelegate = delegate
            objc_setAssociatedObject(webView, "cliNavDelegate", delegate, .OBJC_ASSOCIATION_RETAIN)
            webView.loadFileURL(tempFile, allowingReadAccessTo: inputDir)
        }

        try await waitForMermaid(in: webView)

        await PDFExporter.prepareMermaidForPrint(in: webView)
        let pdfData = try await PDFExporter.generatePDFData(from: webView)
        try pdfData.write(to: outputURL, options: .atomic)

        Logger.pdf.info("CLI export completed: \(outputURL.path)")
    }

    private static func waitForMermaid(in webView: WKWebView) async throws {
        let js = """
        document.querySelectorAll('code.language-mermaid').length === 0
        """

        let timeout: TimeInterval = 30
        let interval: TimeInterval = 0.1
        let start = Date()

        while true {
            if let result = try? await webView.evaluateJavaScript(js) as? Bool, result {
                return
            }
            if Date().timeIntervalSince(start) > timeout {
                Logger.pdf.warning("Mermaid wait timed out after \(timeout)s, proceeding anyway")
                return
            }
            try await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
        }
    }
}

// MARK: - Navigation Delegate

private final class CLINavigationDelegate: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<Void, Error>?

    init(continuation: CheckedContinuation<Void, Error>) {
        self.continuation = continuation
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        continuation?.resume()
        continuation = nil
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
}
