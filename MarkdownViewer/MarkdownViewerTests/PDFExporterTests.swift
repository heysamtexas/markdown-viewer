import XCTest
@testable import MarkdownViewer

final class PDFExporterTests: XCTestCase {

    // MARK: - Print CSS

    func testHTMLTemplate_containsPrintMediaQuery() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("@media print"))
    }

    func testHTMLTemplate_printCSS_forcesWhiteBackground() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("background: white !important"))
    }

    func testHTMLTemplate_printCSS_preventsPageBreakInsideCodeBlocks() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("page-break-inside: avoid"))
    }

    func testHTMLTemplate_printCSS_usesPreWrap() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("pre-wrap"))
    }

    // MARK: - Mermaid Source Preservation

    func testHTMLTemplate_containsDataMermaidSourceAttribute() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains("data-mermaid-source"))
    }

    func testHTMLTemplate_printCSS_constrainsMermaidSVGWidth() {
        let html = HTMLTemplate.wrap("<p>Test</p>", baseURL: nil)

        XCTAssertTrue(html.contains(".mermaid svg"))
        XCTAssertTrue(html.contains("max-width: 100% !important"))
    }
}
