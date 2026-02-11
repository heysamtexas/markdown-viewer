# MarkdownViewer

Native macOS markdown viewer using SwiftUI's DocumentGroup architecture.

## Build & Test

```bash
make build      # Build Release binary
make test       # Run tests with coverage
make install    # Build, sign ad-hoc, install to /Applications
make clean      # Remove build artifacts
make quicklook  # Enable Quick Look extension
make uninstall  # Remove from /Applications
make symlink    # Create /usr/local/bin/mdview (needs sudo)
make unsymlink  # Remove the symlink
```

## Project Structure

```
MarkdownViewer/
├── MarkdownViewer/           # Main app target
│   ├── App/                  # Entry point, document model
│   ├── Views/                # SwiftUI views, WebView wrapper
│   ├── Converters/           # cmark-gfm markdown conversion
│   ├── Utilities/            # HTML template, logging
│   └── Resources/            # Bundled mermaid.min.js
├── MarkdownQuickLook/        # Quick Look extension target
└── MarkdownViewerTests/      # Unit tests
```

## Architecture

- **Document-based**: Uses `DocumentGroup(viewing:)` - each file opens in its own window
- **Rendering**: Markdown → cmark-gfm → HTML → WKWebView
- **Async conversion**: `MarkdownConverter.convert()` runs off main thread
- **CLI export**: `AppLauncher` routes `export` verb to headless `CLIExporter`, otherwise launches SwiftUI GUI

## Security

IMPORTANT: Maintain these security measures:
- CSP header in `HTMLTemplate.swift` restricts script/style sources
- URL scheme validation in `DocumentView.swift` allows only http/https/mailto
- `CMARK_OPT_UNSAFE` is intentionally enabled for raw HTML support

## Quick Look Extension

The Quick Look extension requires manual enablement after installation:

```bash
make quicklook
```

If Quick Look shows raw text, the extension is not enabled. Check System Settings > Privacy & Security > Extensions > Quick Look.

## Dependencies

- [swift-cmark](https://github.com/swiftlang/swift-cmark) (gfm branch) - GitHub Flavored Markdown parsing
- Bundled mermaid.min.js - diagram rendering (no CDN)
