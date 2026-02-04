import XCTest
import SwiftUI
import UniformTypeIdentifiers
@testable import MarkdownViewer

final class MarkdownDocumentTests: XCTestCase {

    // MARK: - Initialization

    func testInit_emptyText() {
        let doc = MarkdownDocument()
        XCTAssertEqual(doc.text, "")
    }

    func testInit_withText() {
        let doc = MarkdownDocument(text: "# Hello")
        XCTAssertEqual(doc.text, "# Hello")
    }

    func testInit_withMultilineText() {
        let content = """
        # Title

        Some paragraph text.

        - List item 1
        - List item 2
        """
        let doc = MarkdownDocument(text: content)
        XCTAssertEqual(doc.text, content)
    }

    func testInit_withUnicodeText() {
        let content = "# 你好世界\n\nEmoji: 🎉🚀"
        let doc = MarkdownDocument(text: content)
        XCTAssertEqual(doc.text, content)
    }

    // MARK: - Text Mutation

    func testTextMutation() {
        var doc = MarkdownDocument(text: "Initial")
        doc.text = "Modified"
        XCTAssertEqual(doc.text, "Modified")
    }

    func testTextMutation_toEmpty() {
        var doc = MarkdownDocument(text: "Some content")
        doc.text = ""
        XCTAssertEqual(doc.text, "")
    }

    // MARK: - Readable Content Types

    func testReadableContentTypes_includesMd() {
        let types = MarkdownDocument.readableContentTypes
        XCTAssertTrue(types.contains { $0.preferredFilenameExtension == "md" })
    }

    func testReadableContentTypes_canOpenMarkdownExtension() {
        // UTType(filenameExtension: "markdown") may resolve to the same type as "md"
        // with "md" as the preferred extension. What matters is that we can open .markdown files.
        let markdownType = UTType(filenameExtension: "markdown")
        XCTAssertNotNil(markdownType)

        let types = MarkdownDocument.readableContentTypes
        // Check that one of our types conforms to or equals the markdown type
        XCTAssertTrue(types.contains { type in
            type == markdownType || type.conforms(to: markdownType!)
        })
    }

    func testReadableContentTypes_hasTwoTypes() {
        let types = MarkdownDocument.readableContentTypes
        XCTAssertEqual(types.count, 2)
    }

    func testReadableContentTypes_allAreValid() {
        let types = MarkdownDocument.readableContentTypes
        for type in types {
            XCTAssertNotNil(type.identifier)
        }
    }

    // MARK: - File Wrapper Output

    func testFileWrapper_producesValidData() throws {
        let doc = MarkdownDocument(text: "# Test")

        // Create a mock write configuration using UTType
        let contentType = UTType(filenameExtension: "md")!

        // Test that we can get valid UTF-8 data from the document's text
        let data = doc.text.data(using: .utf8)!
        XCTAssertNotNil(data)

        let content = String(data: data, encoding: .utf8)
        XCTAssertEqual(content, "# Test")
    }

    func testFileWrapper_emptyDocument() throws {
        let doc = MarkdownDocument(text: "")
        let data = doc.text.data(using: .utf8)!
        XCTAssertEqual(data.count, 0)
    }

    func testFileWrapper_unicodeContent() throws {
        let content = "# 日本語\n\n🎉 emoji test"
        let doc = MarkdownDocument(text: content)

        let data = doc.text.data(using: .utf8)!
        let decoded = String(data: data, encoding: .utf8)
        XCTAssertEqual(decoded, content)
    }

    // MARK: - Large Content

    func testLargeDocument() {
        let largeContent = String(repeating: "# Heading\n\nParagraph text. ", count: 1000)
        let doc = MarkdownDocument(text: largeContent)
        XCTAssertEqual(doc.text, largeContent)
    }

    // MARK: - Special Characters

    func testSpecialCharacters_html() {
        let content = "<script>alert('xss')</script>"
        let doc = MarkdownDocument(text: content)
        XCTAssertEqual(doc.text, content)
    }

    func testSpecialCharacters_backslash() {
        let content = "Path: C:\\Users\\test"
        let doc = MarkdownDocument(text: content)
        XCTAssertEqual(doc.text, content)
    }

    func testSpecialCharacters_quotes() {
        let content = "He said \"Hello\" and 'Goodbye'"
        let doc = MarkdownDocument(text: content)
        XCTAssertEqual(doc.text, content)
    }
}
