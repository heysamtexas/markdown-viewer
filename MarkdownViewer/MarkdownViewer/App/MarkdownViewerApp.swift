import SwiftUI
import OSLog

@main
struct MarkdownViewerApp: App {
    init() {
        Logger.app.info("MarkdownViewer app initializing")
    }

    var body: some Scene {
        DocumentGroup(viewing: MarkdownDocument.self) { file in
            DocumentView(document: file.$document, fileURL: file.fileURL)
        }
    }
}
