import XCTest
@testable import MarkdownViewer

final class HTMLTemplateTests: XCTestCase {

    // MARK: - Basic Structure

    func testWrap_containsDoctype() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("<!DOCTYPE html>"))
    }

    func testWrap_containsHtmlTag() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("<html>"))
        XCTAssertTrue(html.contains("</html>"))
    }

    func testWrap_containsHeadTag() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("<head>"))
        XCTAssertTrue(html.contains("</head>"))
    }

    func testWrap_containsBodyTag() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("<body>"))
        XCTAssertTrue(html.contains("</body>"))
    }

    func testWrap_containsBodyContent() {
        let content = "<h1>My Content</h1>"

        let html = HTMLTemplate.wrap(content, baseURL: nil)

        XCTAssertTrue(html.contains(content))
    }

    // MARK: - Security Headers

    func testWrap_containsCSP() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("Content-Security-Policy"))
    }

    func testWrap_CSP_blocksDefaultSrc() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("default-src 'none'"))
    }

    func testWrap_CSP_allowsInlineScripts() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("script-src 'unsafe-inline'"))
    }

    func testWrap_CSP_allowsInlineStyles() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("style-src 'unsafe-inline'"))
    }

    func testWrap_CSP_allowsLocalImages() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("img-src 'self' file: data:"))
    }

    // MARK: - Meta Tags

    func testWrap_containsCharsetMeta() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("charset=\"utf-8\"") || html.contains("charset=utf-8"))
    }

    func testWrap_containsViewportMeta() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("viewport"))
    }

    // MARK: - Styling

    func testWrap_containsStyles() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("<style>"))
        XCTAssertTrue(html.contains("</style>"))
    }

    func testWrap_containsDarkModeSupport() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("prefers-color-scheme: dark"))
    }

    func testWrap_containsCSSVariables() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("--text-color"))
        XCTAssertTrue(html.contains("--bg-color"))
    }

    // MARK: - Mermaid Support

    func testWrap_containsMermaidInit() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("mermaid.initialize"))
    }

    func testWrap_containsMermaidThemeDetection() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("theme: isDark ? 'dark' : 'default'"))
    }

    func testWrap_containsMermaidCodeBlockHandling() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("code.language-mermaid"))
    }

    // MARK: - Edge Cases

    func testWrap_emptyContent() {
        let html = HTMLTemplate.wrap("", baseURL: nil)

        XCTAssertTrue(html.contains("<body>"))
        XCTAssertTrue(html.contains("</body>"))
    }

    func testWrap_contentWithSpecialCharacters() {
        let content = "<p>Test &amp; \"quotes\" &lt;tags&gt;</p>"

        let html = HTMLTemplate.wrap(content, baseURL: nil)

        XCTAssertTrue(html.contains(content))
    }

    func testWrap_largeContent() {
        let content = String(repeating: "<p>Paragraph</p>", count: 1000)

        let html = HTMLTemplate.wrap(content, baseURL: nil)

        XCTAssertTrue(html.contains(content))
    }
}
