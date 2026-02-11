import AppKit

@main
enum AppLauncher {
    static func main() {
        if CommandLine.arguments.count >= 2 && CommandLine.arguments[1] == "export" {
            CLIExporter.run(arguments: Array(CommandLine.arguments.dropFirst(2)))
        } else {
            MarkdownViewerApp.main()
        }
    }
}
