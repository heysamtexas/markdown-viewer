import Foundation

enum HTMLTemplate {
    // Cache the mermaid script content
    private static let mermaidScript: String = {
        // Bundle.main fails when invoked via symlink (e.g. /usr/local/bin/mdview)
        // Fall back to resolving the executable's real path to find the .app bundle
        let url = Bundle.main.url(forResource: "mermaid.min", withExtension: "js")
            ?? resolvedAppBundle?.url(forResource: "mermaid.min", withExtension: "js")
        guard let url, let content = try? String(contentsOf: url, encoding: .utf8) else {
            return ""
        }
        return content
    }()

    private static let resolvedAppBundle: Bundle? = {
        // _NSGetExecutablePath gives the real binary path even through symlinks
        var buffer = [CChar](repeating: 0, count: Int(PATH_MAX))
        var size = UInt32(PATH_MAX)
        guard _NSGetExecutablePath(&buffer, &size) == 0 else { return nil }
        let realPath = String(cString: buffer)
        let execURL = URL(fileURLWithPath: realPath).resolvingSymlinksInPath()
        // .app/Contents/MacOS/Binary → .app
        let appURL = execURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        guard appURL.pathExtension == "app" else { return nil }
        return Bundle(url: appURL)
    }()

    static func wrap(_ bodyContent: String, baseURL: URL?) -> String {
        """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src 'self' file: data:;">
            <style>
                :root {
                    --text-color: #24292f;
                    --bg-color: #ffffff;
                    --code-bg: #f6f8fa;
                    --border-color: #d0d7de;
                    --link-color: #0969da;
                    --blockquote-color: #57606a;
                }

                @media (prefers-color-scheme: dark) {
                    :root {
                        --text-color: #c9d1d9;
                        --bg-color: #0d1117;
                        --code-bg: #161b22;
                        --border-color: #30363d;
                        --link-color: #58a6ff;
                        --blockquote-color: #8b949e;
                    }
                }

                * {
                    box-sizing: border-box;
                }

                body {
                    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Noto Sans", Helvetica, Arial, sans-serif;
                    font-size: 16px;
                    line-height: 1.6;
                    color: var(--text-color);
                    background-color: var(--bg-color);
                    max-width: 900px;
                    margin: 0 auto;
                    padding: 32px;
                }

                h1, h2, h3, h4, h5, h6 {
                    margin-top: 24px;
                    margin-bottom: 16px;
                    font-weight: 600;
                    line-height: 1.25;
                }

                h1 {
                    font-size: 2em;
                    padding-bottom: 0.3em;
                    border-bottom: 1px solid var(--border-color);
                }

                h2 {
                    font-size: 1.5em;
                    padding-bottom: 0.3em;
                    border-bottom: 1px solid var(--border-color);
                }

                h3 { font-size: 1.25em; }
                h4 { font-size: 1em; }
                h5 { font-size: 0.875em; }
                h6 { font-size: 0.85em; color: var(--blockquote-color); }

                p {
                    margin-top: 0;
                    margin-bottom: 16px;
                }

                a {
                    color: var(--link-color);
                    text-decoration: none;
                }

                a:hover {
                    text-decoration: underline;
                }

                code {
                    font-family: ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, monospace;
                    font-size: 85%;
                    background-color: var(--code-bg);
                    padding: 0.2em 0.4em;
                    border-radius: 6px;
                }

                pre {
                    background-color: var(--code-bg);
                    padding: 16px;
                    overflow: auto;
                    border-radius: 6px;
                    line-height: 1.45;
                }

                pre code {
                    background-color: transparent;
                    padding: 0;
                    font-size: 85%;
                }

                blockquote {
                    margin: 0 0 16px 0;
                    padding: 0 1em;
                    color: var(--blockquote-color);
                    border-left: 0.25em solid var(--border-color);
                }

                ul, ol {
                    margin-top: 0;
                    margin-bottom: 16px;
                    padding-left: 2em;
                }

                li + li {
                    margin-top: 0.25em;
                }

                hr {
                    height: 0.25em;
                    padding: 0;
                    margin: 24px 0;
                    background-color: var(--border-color);
                    border: 0;
                }

                table {
                    border-spacing: 0;
                    border-collapse: collapse;
                    margin-bottom: 16px;
                    width: 100%;
                }

                table th, table td {
                    padding: 6px 13px;
                    border: 1px solid var(--border-color);
                }

                table th {
                    font-weight: 600;
                    background-color: var(--code-bg);
                }

                table tr:nth-child(2n) {
                    background-color: var(--code-bg);
                }

                img {
                    max-width: 100%;
                    height: auto;
                }

                .task-list-item {
                    list-style-type: none;
                }

                .task-list-item input {
                    margin-right: 0.5em;
                }

                /* Mermaid diagram styling */
                .mermaid {
                    text-align: center;
                    margin: 16px 0;
                }

                pre:has(code.language-mermaid) {
                    background: transparent;
                    border: none;
                    padding: 0;
                }

                /* Print styles */
                @media print {
                    :root {
                        --text-color: #24292f !important;
                        --bg-color: #ffffff !important;
                        --code-bg: #f6f8fa !important;
                        --border-color: #d0d7de !important;
                        --link-color: #0969da !important;
                        --blockquote-color: #57606a !important;
                    }

                    body {
                        max-width: none !important;
                        padding: 0 !important;
                        margin: 0 !important;
                        font-size: 12pt !important;
                        background: white !important;
                        color: #24292f !important;
                    }

                    h1, h2, h3, h4, h5, h6 {
                        page-break-after: avoid;
                    }

                    h1 + *, h2 + *, h3 + *, h4 + *, h5 + *, h6 + * {
                        break-before: avoid;
                    }

                    pre, blockquote, table, .mermaid, img {
                        page-break-inside: avoid;
                    }

                    pre {
                        white-space: pre-wrap !important;
                        word-wrap: break-word !important;
                    }

                    .mermaid svg {
                        max-width: 100% !important;
                        height: auto !important;
                    }
                }
            </style>
            <script>\(mermaidScript)</script>
            <script>
                // Detect dark mode
                const isDark = window.matchMedia('(prefers-color-scheme: dark)').matches;

                // Initialize mermaid with theme
                mermaid.initialize({
                    startOnLoad: false,
                    theme: isDark ? 'dark' : 'default',
                    securityLevel: 'loose'
                });

                // Transform mermaid code blocks and render
                document.addEventListener('DOMContentLoaded', async () => {
                    const codeBlocks = document.querySelectorAll('code.language-mermaid');

                    for (let i = 0; i < codeBlocks.length; i++) {
                        const code = codeBlocks[i];
                        const pre = code.parentElement;
                        const content = code.textContent;

                        // Create mermaid container
                        const container = document.createElement('div');
                        container.className = 'mermaid';
                        container.setAttribute('data-mermaid-source', content);

                        try {
                            const { svg } = await mermaid.render(`mermaid-${i}`, content);
                            container.innerHTML = svg;
                        } catch (e) {
                            // If mermaid fails, show original code
                            container.innerHTML = `<pre><code>${content}</code></pre>`;
                            console.error('Mermaid error:', e);
                        }

                        pre.replaceWith(container);
                    }
                });

                // Listen for theme changes
                window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
                    location.reload();
                });
            </script>
        </head>
        <body>
            \(bodyContent)
        </body>
        </html>
        """
    }
}
