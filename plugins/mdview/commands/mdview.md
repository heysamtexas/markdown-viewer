---
description: Preview markdown files or export them to PDF using MarkdownViewer
allowed-tools: Bash(open:*), Bash(mdview:*), Bash(/Applications/MarkdownViewer.app/Contents/MacOS/MarkdownViewer:*), Bash(ls:*), Bash(file:*), Bash(stat:*), Bash(realpath:*)
argument-hint: [preview | export] <file.md> [-o output.pdf]
---

# MarkdownViewer Command

Preview markdown files in the native macOS viewer or export them to PDF.

## Argument Parsing

The user's arguments are: $ARGUMENTS

Parse the arguments to determine:
1. **Action**: `preview` (default) or `export`
2. **Input file**: Path to the markdown file (required)
3. **Output file**: For export, optional `-o output.pdf` (defaults to same name with `.pdf` extension)

If no arguments are provided, look for markdown files in the current directory and ask which one to open.

## Prerequisites

MarkdownViewer must be installed at `/Applications/MarkdownViewer.app`. If not found, tell the user:
```
MarkdownViewer is not installed. Install it from:
  git clone https://github.com/heysamtexas/markdown-viewer && cd markdown-viewer && make install
```

For CLI export, the `mdview` symlink should exist at `/usr/local/bin/mdview`. If not found:
```
The mdview CLI is not on PATH. If MarkdownViewer is installed, create the symlink:
  sudo make symlink    (from the markdown-viewer repo)
```

## Action: Preview (default)

Open the markdown file in MarkdownViewer for viewing:

```bash
open -a MarkdownViewer "<file_path>"
```

- Resolve relative paths to absolute paths before opening
- Verify the file exists before attempting to open
- The app supports `.md`, `.markdown`, `.mdown`, `.mkd`, `.mkdn` extensions

## Action: Export

Export the markdown file to PDF using the headless CLI:

```bash
mdview export "<file_path>" -o "<output_path>"
```

- If no `-o` flag, default output to `<input_name>.pdf` in the same directory
- Resolve relative paths to absolute paths
- Verify the input file exists
- Report the output file path and size on success

## Post-Execution

- **Preview**: Confirm the file was opened ("Opened `file.md` in MarkdownViewer")
- **Export**: Report the output path and file size
- On error: Show the error output and suggest fixes

## Examples

```
/mdview README.md                    # Preview README.md in the app
/mdview preview docs/guide.md        # Preview a specific file
/mdview export README.md             # Export to README.pdf
/mdview export README.md -o out.pdf  # Export to specific path
/mdview                              # List markdown files and ask which to open
```
