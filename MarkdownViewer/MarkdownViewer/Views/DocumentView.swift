import SwiftUI
import WebKit
import OSLog

struct DocumentView: View {
    @Binding var document: MarkdownDocument
    let fileURL: URL?

    @State private var html: String = ""
    @State private var isLoading = true

    private let converter = MarkdownConverter()

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Rendering...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                DocumentWebView(html: html, baseURL: fileURL?.deletingLastPathComponent())
            }
        }
        .frame(minWidth: 500, minHeight: 400)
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

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.preferences.setValue(true, forKey: "developerExtrasEnabled")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        webView.loadHTMLString(html, baseURL: baseURL)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        private let allowedSchemes: Set<String> = ["http", "https", "mailto"]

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
