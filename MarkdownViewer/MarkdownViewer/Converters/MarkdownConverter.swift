import Foundation
import cmark_gfm
import cmark_gfm_extensions

struct MarkdownConverter: DocumentConverter {
    var supportedExtensions: [String] {
        ["md", "markdown"]
    }

    init() {
        // Register GFM extensions (tables, strikethrough, autolinks, tasklists)
        cmark_gfm_core_extensions_ensure_registered()
    }

    func convert(_ content: String) async -> String {
        // Run conversion on background thread to avoid blocking UI
        await Task.detached(priority: .userInitiated) {
            self.convertSync(content)
        }.value
    }

    private func convertSync(_ content: String) -> String {
        // Create parser with GFM options
        let options = CMARK_OPT_SMART | CMARK_OPT_UNSAFE | CMARK_OPT_HARDBREAKS
        guard let parser = cmark_parser_new(options) else {
            return "<p>Failed to create parser</p>"
        }
        defer { cmark_parser_free(parser) }

        // Attach GFM extensions
        let extensionNames = ["table", "strikethrough", "autolink", "tasklist"]
        for name in extensionNames {
            if let ext = cmark_find_syntax_extension(name) {
                cmark_parser_attach_syntax_extension(parser, ext)
            }
        }

        // Parse the markdown
        cmark_parser_feed(parser, content, content.utf8.count)
        guard let doc = cmark_parser_finish(parser) else {
            return "<p>Failed to parse markdown</p>"
        }
        defer { cmark_node_free(doc) }

        // Render to HTML
        guard let html = cmark_render_html(doc, options, cmark_parser_get_syntax_extensions(parser)) else {
            return "<p>Failed to render HTML</p>"
        }
        defer { free(html) }

        return String(cString: html)
    }
}
