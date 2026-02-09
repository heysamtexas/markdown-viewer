import SwiftUI
import OSLog

@main
struct MarkdownViewerApp: App {
    @FocusedValue(\.zoomLevel) var zoomLevel

    init() {
        Logger.app.info("MarkdownViewer app initializing")
    }

    var body: some Scene {
        DocumentGroup(viewing: MarkdownDocument.self) { file in
            DocumentView(document: file.$document, fileURL: file.fileURL)
        }
        .commands {
            CommandGroup(after: .toolbar) {
                Button("Zoom In") {
                    guard let zoomLevel else { return }
                    zoomLevel.wrappedValue = min(zoomLevel.wrappedValue + 0.1, 3.0)
                }
                .keyboardShortcut("+", modifiers: .command)

                Button("Zoom Out") {
                    guard let zoomLevel else { return }
                    zoomLevel.wrappedValue = max(zoomLevel.wrappedValue - 0.1, 0.5)
                }
                .keyboardShortcut("-", modifiers: .command)

                Button("Actual Size") {
                    guard let zoomLevel else { return }
                    zoomLevel.wrappedValue = 1.0
                }
                .keyboardShortcut("0", modifiers: .command)
            }
        }
    }
}
