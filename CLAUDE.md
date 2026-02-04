# MarkdownViewer

Native macOS markdown viewer using SwiftUI's DocumentGroup architecture.

## Build & Test

```bash
# Build
xcodebuild -scheme MarkdownViewer -configuration Release -destination 'platform=macOS' build

# Run tests with coverage
xcodebuild test -scheme MarkdownViewer -destination 'platform=macOS' -enableCodeCoverage YES

# View coverage report (after test run)
xcrun xccov view --report ~/Library/Developer/Xcode/DerivedData/MarkdownViewer-*/Logs/Test/*.xcresult
```

## Install to /Applications

```bash
# Build, sign ad-hoc, and install
xcodebuild -scheme MarkdownViewer -configuration Release -destination 'platform=macOS' build
codesign --force --deep --sign - ~/Library/Developer/Xcode/DerivedData/MarkdownViewer-*/Build/Products/Release/MarkdownViewer.app
cp -R ~/Library/Developer/Xcode/DerivedData/MarkdownViewer-*/Build/Products/Release/MarkdownViewer.app /Applications/
xattr -dr com.apple.quarantine /Applications/MarkdownViewer.app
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

## Security

IMPORTANT: Maintain these security measures:
- CSP header in `HTMLTemplate.swift` restricts script/style sources
- URL scheme validation in `DocumentView.swift` allows only http/https/mailto
- `CMARK_OPT_UNSAFE` is intentionally enabled for raw HTML support

## Quick Look Extension

The Quick Look extension requires manual enablement after installation:

```bash
# Enable the extension
pluginkit -e use -i com.example.MarkdownViewer.QuickLook
qlmanage -r
```

If Quick Look shows raw text, the extension is not enabled. Check System Settings > Privacy & Security > Extensions > Quick Look.

## Dependencies

- [swift-cmark](https://github.com/swiftlang/swift-cmark) (gfm branch) - GitHub Flavored Markdown parsing
- Bundled mermaid.min.js - diagram rendering (no CDN)
