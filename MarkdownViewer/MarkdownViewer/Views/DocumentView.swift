import SwiftUI
import WebKit
import OSLog

@MainActor
class WebViewStore: ObservableObject {
    var webView: WKWebView?
}

struct DocumentView: View {
    @Binding var document: MarkdownDocument
    let fileURL: URL?

    @State private var html: String = ""
    @State private var isLoading = true
    @AppStorage("zoomLevel") private var zoomLevel: Double = 1.0
    @StateObject private var webViewStore = WebViewStore()

    private let converter = MarkdownConverter()

    private var documentTitle: String {
        fileURL?.lastPathComponent ?? "Untitled"
    }

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Rendering...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                DocumentWebView(html: html, baseURL: fileURL?.deletingLastPathComponent(), zoomLevel: zoomLevel, webViewStore: webViewStore)
            }
        }
        .frame(minWidth: 500, minHeight: 400)
        .focusedSceneValue(\.zoomLevel, $zoomLevel)
        .focusedSceneValue(\.printAction) {
            guard let webView = webViewStore.webView else { return }
            PDFExporter.printDocument(from: webView, title: documentTitle)
        }
        .focusedSceneValue(\.exportPDFAction) {
            guard let webView = webViewStore.webView else { return }
            PDFExporter.exportPDF(from: webView, title: documentTitle)
        }
        .task(id: document.text) {
            await renderMarkdown()
        }
    }

    private func renderMarkdown() async {
        isLoading = true
        let converted = await converter.convert(document.text)
        let wrapped = HTMLTemplate.wrap(converted, baseURL: fileURL?.deletingLastPathComponent())
        html = wrapped
        isLoading = false
    }
}

/// WebView for document display - each document window gets its own
struct DocumentWebView: NSViewRepresentable {
    let html: String
    let baseURL: URL?
    let zoomLevel: Double
    let webViewStore: WebViewStore

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.preferences.setValue(true, forKey: "developerExtrasEnabled")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsMagnification = true
        webView.pageZoom = CGFloat(zoomLevel)
        webViewStore.webView = webView
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        if context.coordinator.lastHTML != html {
            context.coordinator.lastHTML = html
            webView.loadHTMLString(html, baseURL: baseURL)
        }
        webView.pageZoom = CGFloat(zoomLevel)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        private let allowedSchemes: Set<String> = ["http", "https", "mailto"]
        var lastHTML: String?

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            // Allow initial page load
            if navigationAction.navigationType == .other {
                decisionHandler(.allow)
                return
            }

            // Validate scheme for link clicks
            guard let scheme = url.scheme?.lowercased(),
                  allowedSchemes.contains(scheme) else {
                Logger.webview.warning("Blocked navigation to: \(url.absoluteString)")
                decisionHandler(.cancel)
                return
            }

            // Open in default browser
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Logger.webview.info("Document loaded")
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            Logger.webview.error("WebView crashed, reloading")
            webView.reload()
        }
    }
}
