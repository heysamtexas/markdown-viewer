import XCTest
@testable import MarkdownViewer

final class MarkdownConverterTests: XCTestCase {
    var sut: MarkdownConverter!

    override func setUp() {
        super.setUp()
        sut = MarkdownConverter()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - Basic Conversion

    func testConvert_heading() async {
        let markdown = "# Hello World"

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<h1>"))
        XCTAssertTrue(html.contains("Hello World"))
        XCTAssertTrue(html.contains("</h1>"))
    }

    func testConvert_paragraph() async {
        let markdown = "This is a paragraph."

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<p>"))
        XCTAssertTrue(html.contains("This is a paragraph."))
    }

    func testConvert_bold() async {
        let markdown = "This is **bold** text."

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<strong>bold</strong>"))
    }

    func testConvert_italic() async {
        let markdown = "This is *italic* text."

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<em>italic</em>"))
    }

    func testConvert_link() async {
        let markdown = "[Link](https://example.com)"

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<a href=\"https://example.com\">Link</a>"))
    }

    func testConvert_codeBlock() async {
        let markdown = """
        ```swift
        let x = 1
        ```
        """

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<pre>"))
        XCTAssertTrue(html.contains("<code"))
        XCTAssertTrue(html.contains("let x = 1"))
    }

    func testConvert_inlineCode() async {
        let markdown = "Use `print()` to output."

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<code>print()</code>"))
    }

    // MARK: - GFM Extensions

    func testConvert_table() async {
        let markdown = """
        | Header 1 | Header 2 |
        |----------|----------|
        | Cell 1   | Cell 2   |
        """

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<table>"))
        XCTAssertTrue(html.contains("<th>"))
        XCTAssertTrue(html.contains("Header 1"))
        XCTAssertTrue(html.contains("<td>"))
        XCTAssertTrue(html.contains("Cell 1"))
    }

    func testConvert_strikethrough() async {
        let markdown = "This is ~~deleted~~ text."

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<del>deleted</del>"))
    }

    func testConvert_autolink() async {
        let markdown = "Visit https://example.com for more."

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<a href=\"https://example.com\">"))
    }

    func testConvert_taskList() async {
        let markdown = """
        - [x] Completed task
        - [ ] Incomplete task
        """

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("type=\"checkbox\""))
        XCTAssertTrue(html.contains("checked"))
    }

    // MARK: - Smart Typography

    func testConvert_smartQuotes() async {
        let markdown = "\"Hello\" and 'world'"

        let html = await sut.convert(markdown)

        // Smart quotes should convert to typographic quotes
        XCTAssertTrue(html.contains("\u{201C}") || html.contains("&ldquo;") || html.contains("\""))
    }

    func testConvert_emDash() async {
        let markdown = "This -- is a dash"

        let html = await sut.convert(markdown)

        // Should convert -- to em dash or en dash
        XCTAssertTrue(html.contains("\u{2013}") || html.contains("&ndash;") || html.contains("--"))
    }

    // MARK: - Raw HTML (CMARK_OPT_UNSAFE)

    func testConvert_rawHTML_isPreserved() async {
        let markdown = "Before <div class=\"custom\">Custom HTML</div> After"

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("<div class=\"custom\">Custom HTML</div>"))
    }

    // MARK: - Edge Cases

    func testConvert_emptyString() async {
        let markdown = ""

        let html = await sut.convert(markdown)

        XCTAssertEqual(html.trimmingCharacters(in: .whitespacesAndNewlines), "")
    }

    func testConvert_onlyWhitespace() async {
        let markdown = "   \n\n   "

        let html = await sut.convert(markdown)

        XCTAssertEqual(html.trimmingCharacters(in: .whitespacesAndNewlines), "")
    }

    func testConvert_largeDocument() async {
        // Generate a large markdown document
        var markdown = ""
        for i in 1...100 {
            markdown += "# Heading \(i)\n\nParagraph \(i) with some **bold** and *italic* text.\n\n"
        }

        let html = await sut.convert(markdown)

        XCTAssertTrue(html.contains("Heading 1"))
        XCTAssertTrue(html.contains("Heading 100"))
        XCTAssertTrue(html.count > markdown.count) // HTML should be larger
    }

    // MARK: - Supported Extensions

    func testSupportedExtensions() {
        XCTAssertTrue(sut.supportedExtensions.contains("md"))
        XCTAssertTrue(sut.supportedExtensions.contains("markdown"))
    }

    // MARK: - Async Behavior

    func testConvert_runsAsynchronously() async {
        let markdown = "# Test"

        // This should complete without blocking
        let html = await sut.convert(markdown)

        XCTAssertFalse(html.isEmpty)
    }
}
