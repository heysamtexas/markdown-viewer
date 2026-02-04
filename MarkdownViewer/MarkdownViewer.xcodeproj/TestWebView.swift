import SwiftUI
import WebKit

/// Simple test view to verify WebKit works at all
struct TestWebView: View {
    var body: some View {
        VStack {
            Text("Testing WebKit")
                .font(.headline)
                .padding()
            
            SimpleWebView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct SimpleWebView: NSViewRepresentable {
    func makeNSView(context: Context) -> WKWebView {
        print("🔧 Creating WKWebView...")
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        return webView
    }
    
    func updateNSView(_ webView: WKWebView, context: Context) {
        let simpleHTML = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <style>
                body {
                    font-family: -apple-system;
                    padding: 40px;
                    font-size: 24px;
                }
            </style>
        </head>
        <body>
            <h1>✅ WebKit is Working!</h1>
            <p>If you can see this, WebKit loads successfully.</p>
        </body>
        </html>
        """
        
        print("🚀 Loading test HTML...")
        webView.loadHTMLString(simpleHTML, baseURL: nil)
    }
}

#Preview {
    TestWebView()
        .frame(width: 600, height: 400)
}
