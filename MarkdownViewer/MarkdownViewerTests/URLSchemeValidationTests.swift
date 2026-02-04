import XCTest
import WebKit
@testable import MarkdownViewer

final class URLSchemeValidationTests: XCTestCase {

    // MARK: - Allowed Schemes

    func testAllowedSchemes_http() {
        let url = URL(string: "http://example.com")!
        XCTAssertTrue(isSchemeAllowed(url))
    }

    func testAllowedSchemes_https() {
        let url = URL(string: "https://example.com")!
        XCTAssertTrue(isSchemeAllowed(url))
    }

    func testAllowedSchemes_mailto() {
        let url = URL(string: "mailto:test@example.com")!
        XCTAssertTrue(isSchemeAllowed(url))
    }

    func testAllowedSchemes_httpUppercase() {
        let url = URL(string: "HTTP://example.com")!
        XCTAssertTrue(isSchemeAllowed(url))
    }

    func testAllowedSchemes_httpsUppercase() {
        let url = URL(string: "HTTPS://example.com")!
        XCTAssertTrue(isSchemeAllowed(url))
    }

    // MARK: - Blocked Schemes

    func testBlockedSchemes_javascript() {
        let url = URL(string: "javascript:alert(1)")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_javascriptUppercase() {
        let url = URL(string: "JAVASCRIPT:alert(1)")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_file() {
        let url = URL(string: "file:///etc/passwd")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_data() {
        let url = URL(string: "data:text/html,<script>alert(1)</script>")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_vbscript() {
        let url = URL(string: "vbscript:msgbox(1)")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_about() {
        let url = URL(string: "about:blank")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_blob() {
        let url = URL(string: "blob:http://example.com/uuid")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_ftp() {
        let url = URL(string: "ftp://example.com/file")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_tel() {
        // tel: could be allowed, but we're being conservative
        let url = URL(string: "tel:+1234567890")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    func testBlockedSchemes_customScheme() {
        let url = URL(string: "myapp://action")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    // MARK: - Edge Cases

    func testNoScheme() {
        // URL without scheme
        let url = URL(string: "example.com")!
        XCTAssertFalse(isSchemeAllowed(url))
    }

    // MARK: - Helper

    /// Mirrors the logic in DocumentWebView.Coordinator
    private func isSchemeAllowed(_ url: URL) -> Bool {
        let allowedSchemes: Set<String> = ["http", "https", "mailto"]
        guard let scheme = url.scheme?.lowercased() else {
            return false
        }
        return allowedSchemes.contains(scheme)
    }
}

// MARK: - DocumentWebView.Coordinator Integration Tests

@MainActor
final class DocumentWebViewCoordinatorIntegrationTests: XCTestCase {
    var coordinator: DocumentWebView.Coordinator!
    var webView: WKWebView!

    override func setUp() {
        super.setUp()
        coordinator = DocumentWebView.Coordinator()
        webView = WKWebView()
    }

    override func tearDown() {
        coordinator = nil
        webView = nil
        super.tearDown()
    }

    // Note: Full navigation delegate testing requires more complex setup
    // These tests verify the coordinator can be instantiated and used

    func testCoordinator_canBeCreated() {
        XCTAssertNotNil(coordinator)
    }

    func testCoordinator_conformsToWKNavigationDelegate() {
        XCTAssertTrue(coordinator is WKNavigationDelegate)
    }
}
