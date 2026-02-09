import OSLog

extension Logger {
    static let subsystem = Bundle.main.bundleIdentifier ?? "com.example.MarkdownViewer"

    static let app = Logger(subsystem: subsystem, category: "app")
    static let files = Logger(subsystem: subsystem, category: "files")
    static let webview = Logger(subsystem: subsystem, category: "webview")
    static let ui = Logger(subsystem: subsystem, category: "ui")
    static let pdf = Logger(subsystem: subsystem, category: "pdf")
}
