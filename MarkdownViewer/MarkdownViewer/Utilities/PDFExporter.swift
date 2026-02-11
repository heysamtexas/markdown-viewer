import AppKit
import WebKit
import OSLog

@MainActor
enum PDFExporter {

    static func printDocument(from webView: WKWebView, title: String) {
        Logger.pdf.info("Starting print for: \(title)")

        Task {
            await prepareMermaidForPrint(in: webView)

            let printInfo = makePrintInfo()
            let printOperation = webView.printOperation(with: printInfo)
            printOperation.jobTitle = title

            guard let window = webView.window else {
                Logger.pdf.error("No window available for print sheet")
                await restoreMermaidAfterPrint(in: webView)
                return
            }

            printOperation.runModal(for: window, delegate: PrintDelegate(webView: webView), didRun: #selector(PrintDelegate.printOperationDidRun(_:success:contextInfo:)), contextInfo: nil)
        }
    }

    static func exportPDF(from webView: WKWebView, title: String) {
        Logger.pdf.info("Starting PDF export for: \(title)")

        Task {
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.pdf]
            panel.nameFieldStringValue = title.hasSuffix(".md")
                ? String(title.dropLast(3)) + ".pdf"
                : title + ".pdf"
            panel.canCreateDirectories = true

            guard let window = webView.window else {
                Logger.pdf.error("No window available for save panel")
                return
            }

            let response = await panel.beginSheetModal(for: window)
            guard response == .OK, let url = panel.url else {
                Logger.pdf.info("PDF export cancelled")
                return
            }

            await prepareMermaidForPrint(in: webView)

            do {
                let pdfData = try await generatePDFData(from: webView)
                try pdfData.write(to: url, options: .atomic)
                Logger.pdf.info("PDF exported to: \(url.path)")
            } catch {
                Logger.pdf.error("PDF export failed: \(error.localizedDescription)")
                let alert = NSAlert(error: error)
                await alert.beginSheetModal(for: window)
            }

            await restoreMermaidAfterPrint(in: webView)
        }
    }

    static func generatePDFData(from webView: WKWebView) async throws -> Data {
        if #available(macOS 13.3, *) {
            let config = WKPDFConfiguration()
            config.rect = .null // full page
            return try await webView.pdf(configuration: config)
        } else {
            return try await createPDFViaePrintOperation(from: webView)
        }
    }

    // MARK: - Private

    static func prepareMermaidForPrint(in webView: WKWebView) async {
        let js = """
        (async () => {
            const diagrams = document.querySelectorAll('.mermaid[data-mermaid-source]');
            if (diagrams.length === 0) return;
            mermaid.initialize({ startOnLoad: false, theme: 'default', securityLevel: 'loose' });
            for (let i = 0; i < diagrams.length; i++) {
                const el = diagrams[i];
                const source = el.getAttribute('data-mermaid-source');
                try {
                    const { svg } = await mermaid.render('mermaid-print-' + i, source);
                    el.innerHTML = svg;
                } catch (e) { console.error('Mermaid print re-render error:', e); }
            }
        })();
        """
        do {
            try await webView.evaluateJavaScript(js)
        } catch {
            Logger.pdf.warning("Mermaid print prep failed: \(error.localizedDescription)")
        }
    }

    fileprivate static func restoreMermaidAfterPrint(in webView: WKWebView) async {
        let js = """
        (async () => {
            const diagrams = document.querySelectorAll('.mermaid[data-mermaid-source]');
            if (diagrams.length === 0) return;
            const isDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
            mermaid.initialize({ startOnLoad: false, theme: isDark ? 'dark' : 'default', securityLevel: 'loose' });
            for (let i = 0; i < diagrams.length; i++) {
                const el = diagrams[i];
                const source = el.getAttribute('data-mermaid-source');
                try {
                    const { svg } = await mermaid.render('mermaid-restore-' + i, source);
                    el.innerHTML = svg;
                } catch (e) { console.error('Mermaid restore error:', e); }
            }
        })();
        """
        do {
            try await webView.evaluateJavaScript(js)
        } catch {
            Logger.pdf.warning("Mermaid restore failed: \(error.localizedDescription)")
        }
    }

    private static func makePrintInfo() -> NSPrintInfo {
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.topMargin = 36
        info.bottomMargin = 36
        info.leftMargin = 36
        info.rightMargin = 36
        info.isHorizontallyCentered = true
        info.isVerticallyCentered = false
        return info
    }

    @available(macOS, deprecated: 13.3, message: "Use webView.pdf(configuration:) instead")
    private static func createPDFViaePrintOperation(from webView: WKWebView) async throws -> Data {
        let printInfo = makePrintInfo()
        printInfo.jobDisposition = .save
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        printInfo.dictionary().setObject(tempURL, forKey: NSPrintInfo.AttributeKey.jobSavingURL as NSCopying)
        let op = webView.printOperation(with: printInfo)
        op.showsPrintPanel = false
        op.showsProgressPanel = false
        op.run()
        defer { try? FileManager.default.removeItem(at: tempURL) }
        return try Data(contentsOf: tempURL)
    }
}

// MARK: - Print Delegate

private class PrintDelegate: NSObject {
    let webView: WKWebView

    init(webView: WKWebView) {
        self.webView = webView
    }

    @objc func printOperationDidRun(_ printOperation: NSPrintOperation, success: Bool, contextInfo: UnsafeMutableRawPointer?) {
        Task { @MainActor in
            await PDFExporter.restoreMermaidAfterPrint(in: webView)
        }
    }
}
