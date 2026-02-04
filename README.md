# MarkdownViewer

A lightweight, native macOS application for viewing Markdown files with GitHub Flavored Markdown support and Mermaid diagram rendering.

## Features

- **Native macOS Experience**: Document-based architecture with multi-window support
- **GitHub Flavored Markdown**: Tables, task lists, strikethrough, autolinks via cmark-gfm
- **Mermaid Diagrams**: Flowcharts, sequence diagrams, and more (bundled locally, no CDN)
- **Quick Look Extension**: Preview markdown files in Finder with spacebar
- **Dark Mode**: Automatic theme switching based on system appearance
- **Security Hardened**: Content Security Policy, URL scheme validation

## System Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15+ (for building from source)

## Installation

### From Source

```bash
git clone <repo-url>
cd markdown-viewer/MarkdownViewer
xcodebuild -scheme MarkdownViewer -configuration Release build
```

The built app will be in `~/Library/Developer/Xcode/DerivedData/MarkdownViewer-*/Build/Products/Release/`

### Enable Quick Look

After installation, enable the Quick Look extension:

1. Open **System Settings** > **Privacy & Security** > **Extensions** > **Quick Look**
2. Enable **MarkdownViewer**

Or via terminal:
```bash
pluginkit -e use -i com.example.MarkdownViewer.QuickLook
qlmanage -r
```

## Usage

- **Open files**: File > Open (⌘O), drag-and-drop, or double-click .md files
- **Quick Look**: Select a .md file in Finder and press Space
- **Multiple files**: Each file opens in its own window

## Supported File Types

- `.md`
- `.markdown`

## Technical Details

| Component | Technology |
|-----------|------------|
| UI Framework | SwiftUI |
| Document Model | FileDocument protocol |
| Markdown Parser | cmark-gfm (Swift Package) |
| Rendering | WKWebView |
| Diagrams | Mermaid.js (bundled) |

## License

MIT

## Contributing

This project is maintained with agentic coding tools. See `CLAUDE.md` for development workflow.
