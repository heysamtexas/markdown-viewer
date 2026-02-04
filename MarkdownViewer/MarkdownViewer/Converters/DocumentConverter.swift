import Foundation

/// Protocol for document converters that transform source content to HTML
protocol DocumentConverter: Sendable {
    /// The file extensions this converter handles
    var supportedExtensions: [String] { get }

    /// Convert source content to HTML (runs on background thread)
    func convert(_ content: String) async -> String
}
