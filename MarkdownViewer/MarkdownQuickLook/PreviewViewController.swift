import Cocoa
import Quartz

class PreviewViewController: NSViewController, QLPreviewingController {

    private var textView: NSTextView!
    private var scrollView: NSScrollView!

    override func loadView() {
        scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autoresizingMask = [.width, .height]

        textView = NSTextView(frame: scrollView.bounds)
        textView.isEditable = false
        textView.isSelectable = true
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 20, height: 20)
        textView.backgroundColor = NSColor.textBackgroundColor

        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: scrollView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)

        scrollView.documentView = textView
        self.view = scrollView
    }

    func preparePreviewOfFile(at url: URL, completionHandler handler: @escaping (Error?) -> Void) {
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            let attributedString = parseMarkdown(content)

            DispatchQueue.main.async { [weak self] in
                self?.textView.textStorage?.setAttributedString(attributedString)
                handler(nil)
            }
        } catch {
            handler(error)
        }
    }

    private func parseMarkdown(_ content: String) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let lines = content.components(separatedBy: .newlines)

        let bodyFont = NSFont.systemFont(ofSize: 13)
        let h1Font = NSFont.boldSystemFont(ofSize: 24)
        let h2Font = NSFont.boldSystemFont(ofSize: 20)
        let h3Font = NSFont.boldSystemFont(ofSize: 16)
        let codeFont = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        let boldFont = NSFont.boldSystemFont(ofSize: 13)

        let textColor = NSColor.textColor

        var index = 0
        while index < lines.count {
            let line = lines[index]

            // Check for table (starts with |)
            if line.hasPrefix("|") || (line.contains("|") && index + 1 < lines.count && lines[index + 1].contains("|---")) {
                // Collect all table lines
                var tableLines: [String] = []
                var tableIndex = index
                while tableIndex < lines.count && (lines[tableIndex].contains("|") || lines[tableIndex].trimmingCharacters(in: .whitespaces).isEmpty) {
                    let tableLine = lines[tableIndex]
                    if tableLine.trimmingCharacters(in: .whitespaces).isEmpty && !tableLines.isEmpty {
                        break
                    }
                    if tableLine.contains("|") {
                        tableLines.append(tableLine)
                    }
                    tableIndex += 1
                }

                if tableLines.count >= 2 {
                    let tableAttr = renderTable(tableLines, font: codeFont, textColor: textColor)
                    result.append(tableAttr)
                    result.append(NSAttributedString(string: "\n"))
                    index = tableIndex
                    continue
                }
            }

            var text = line
            var font = bodyFont
            var topSpacing: CGFloat = 4
            var bottomSpacing: CGFloat = 4

            // Headings
            if line.hasPrefix("### ") {
                text = String(line.dropFirst(4))
                font = h3Font
                topSpacing = 16
                bottomSpacing = 8
            } else if line.hasPrefix("## ") {
                text = String(line.dropFirst(3))
                font = h2Font
                topSpacing = 20
                bottomSpacing = 10
            } else if line.hasPrefix("# ") {
                text = String(line.dropFirst(2))
                font = h1Font
                topSpacing = 24
                bottomSpacing = 12
            } else if line.hasPrefix("```") || line.hasPrefix("~~~") {
                font = codeFont
            } else if line.hasPrefix("    ") || line.hasPrefix("\t") {
                font = codeFont
            } else if line.hasPrefix("> ") {
                text = "│ " + String(line.dropFirst(2))
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") || line.hasPrefix("+ ") {
                text = "•  " + String(line.dropFirst(2))
            } else if line.range(of: #"^\d+\.\s"#, options: .regularExpression) != nil {
                text = line
            }

            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.paragraphSpacingBefore = index == 0 ? 0 : topSpacing
            paragraphStyle.paragraphSpacing = bottomSpacing

            let attrText = processInlineFormatting(text, baseFont: font, boldFont: boldFont, codeFont: codeFont)
            let mutableAttrText = NSMutableAttributedString(attributedString: attrText)

            let fullRange = NSRange(location: 0, length: mutableAttrText.length)
            mutableAttrText.addAttribute(.paragraphStyle, value: paragraphStyle, range: fullRange)
            mutableAttrText.addAttribute(.foregroundColor, value: textColor, range: fullRange)

            mutableAttrText.enumerateAttribute(.font, in: fullRange, options: []) { value, range, _ in
                if value == nil {
                    mutableAttrText.addAttribute(.font, value: font, range: range)
                }
            }

            result.append(mutableAttrText)
            result.append(NSAttributedString(string: "\n"))
            index += 1
        }

        return result
    }

    private func renderTable(_ lines: [String], font: NSFont, textColor: NSColor) -> NSAttributedString {
        // Parse cells from each row
        var rows: [[String]] = []
        var separatorIndex: Int? = nil

        for (index, line) in lines.enumerated() {
            // Check if this is a separator line (|---|---|)
            if line.contains("---") {
                separatorIndex = index
                continue
            }

            let cells = line
                .trimmingCharacters(in: .whitespaces)
                .split(separator: "|", omittingEmptySubsequences: false)
                .map { String($0).trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty || rows.isEmpty }

            // Remove empty first/last elements from leading/trailing |
            var cleanedCells = cells
            if cleanedCells.first?.isEmpty == true { cleanedCells.removeFirst() }
            if cleanedCells.last?.isEmpty == true { cleanedCells.removeLast() }

            if !cleanedCells.isEmpty {
                rows.append(cleanedCells)
            }
        }

        guard !rows.isEmpty else {
            return NSAttributedString(string: lines.joined(separator: "\n"))
        }

        // Calculate column widths
        let columnCount = rows.map { $0.count }.max() ?? 0
        var columnWidths = [Int](repeating: 0, count: columnCount)

        for row in rows {
            for (colIndex, cell) in row.enumerated() where colIndex < columnCount {
                columnWidths[colIndex] = max(columnWidths[colIndex], cell.count)
            }
        }

        // Build formatted table
        let result = NSMutableAttributedString()
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.paragraphSpacing = 2

        for (rowIndex, row) in rows.enumerated() {
            var formattedRow = ""
            for colIndex in 0..<columnCount {
                let cell = colIndex < row.count ? row[colIndex] : ""
                let padded = cell.padding(toLength: columnWidths[colIndex], withPad: " ", startingAt: 0)
                formattedRow += colIndex == 0 ? padded : "  │  " + padded
            }

            let rowAttr = NSMutableAttributedString(string: formattedRow + "\n", attributes: [
                .font: font,
                .foregroundColor: textColor,
                .paragraphStyle: paragraphStyle
            ])

            // Bold the header row
            if rowIndex == 0 {
                let boldFont = NSFont.monospacedSystemFont(ofSize: font.pointSize, weight: .bold)
                rowAttr.addAttribute(.font, value: boldFont, range: NSRange(location: 0, length: formattedRow.count))
            }

            result.append(rowAttr)

            // Add separator after header
            if rowIndex == 0 && rows.count > 1 {
                let separatorLine = columnWidths.enumerated().map { (index, width) in
                    String(repeating: "─", count: width)
                }.joined(separator: "──┼──")

                let sepAttr = NSAttributedString(string: separatorLine + "\n", attributes: [
                    .font: font,
                    .foregroundColor: NSColor.secondaryLabelColor,
                    .paragraphStyle: paragraphStyle
                ])
                result.append(sepAttr)
            }
        }

        return result
    }

    private func processInlineFormatting(_ text: String, baseFont: NSFont, boldFont: NSFont, codeFont: NSFont) -> NSAttributedString {
        let result = NSMutableAttributedString(string: text, attributes: [.font: baseFont])

        // Bold: **text** or __text__
        let boldPatterns = [#"\*\*(.+?)\*\*"#, #"__(.+?)__"#]
        for pattern in boldPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern) {
                let matches = regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
                for match in matches.reversed() {
                    if match.numberOfRanges >= 2 {
                        let fullRange = match.range(at: 0)
                        let contentRange = match.range(at: 1)
                        if let contentSwiftRange = Range(contentRange, in: text) {
                            let content = String(text[contentSwiftRange])
                            let boldAttr = NSAttributedString(string: content, attributes: [.font: boldFont])
                            result.replaceCharacters(in: fullRange, with: boldAttr)
                        }
                    }
                }
            }
        }

        // Inline code: `text`
        if let regex = try? NSRegularExpression(pattern: #"`([^`]+)`"#) {
            let currentText = result.string
            let matches = regex.matches(in: currentText, range: NSRange(currentText.startIndex..., in: currentText))
            for match in matches.reversed() {
                if match.numberOfRanges >= 2 {
                    let fullRange = match.range(at: 0)
                    let contentRange = match.range(at: 1)
                    if let contentSwiftRange = Range(contentRange, in: currentText) {
                        let content = String(currentText[contentSwiftRange])
                        let codeAttr = NSAttributedString(string: content, attributes: [
                            .font: codeFont,
                            .backgroundColor: NSColor.quaternaryLabelColor
                        ])
                        result.replaceCharacters(in: fullRange, with: codeAttr)
                    }
                }
            }
        }

        return result
    }
}
