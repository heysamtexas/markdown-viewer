import XCTest
@testable import MarkdownViewer

final class CLIExporterTests: XCTestCase {

    func testMissingInputThrows() {
        XCTAssertThrowsError(try CLIExporter.parseArguments([])) { error in
            XCTAssertTrue(error.localizedDescription.contains("Missing input file"))
        }
    }

    func testUnsupportedExtensionThrows() {
        XCTAssertThrowsError(try CLIExporter.parseArguments(["file.txt", "-o", "out.pdf"])) { error in
            XCTAssertTrue(error.localizedDescription.contains("Unsupported input extension"))
        }
    }

    func testInputNotFoundThrows() throws {
        XCTAssertThrowsError(try CLIExporter.parseArguments(["/nonexistent/file.md", "-o", "out.pdf"])) { error in
            XCTAssertTrue(error.localizedDescription.contains("Input file not found"))
        }
    }

    func testMissingOutputFlagThrows() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test_cli_\(UUID().uuidString).md")
        try "# Test".write(to: tempFile, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempFile) }

        XCTAssertThrowsError(try CLIExporter.parseArguments([tempFile.path])) { error in
            XCTAssertTrue(error.localizedDescription.contains("Missing -o flag"))
        }
    }

    func testMissingOutputPathThrows() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test_cli_\(UUID().uuidString).md")
        try "# Test".write(to: tempFile, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempFile) }

        XCTAssertThrowsError(try CLIExporter.parseArguments([tempFile.path, "-o"])) { error in
            XCTAssertTrue(error.localizedDescription.contains("Missing output path"))
        }
    }

    func testOutputNotPDFThrows() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test_cli_\(UUID().uuidString).md")
        try "# Test".write(to: tempFile, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempFile) }

        XCTAssertThrowsError(try CLIExporter.parseArguments([tempFile.path, "-o", "out.txt"])) { error in
            XCTAssertTrue(error.localizedDescription.contains(".pdf extension"))
        }
    }

    func testValidArgumentsSucceed() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test_cli_\(UUID().uuidString).md")
        try "# Test".write(to: tempFile, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempFile) }

        let result = try CLIExporter.parseArguments([tempFile.path, "-o", "/tmp/out.pdf"])
        XCTAssertEqual(result.input.lastPathComponent, tempFile.lastPathComponent)
        XCTAssertEqual(result.output.pathExtension, "pdf")
    }
}
