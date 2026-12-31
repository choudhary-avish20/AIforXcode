import SwiftUI
import AppKit

struct ReplyBlock: Identifiable {
    let id: Int
    let text: AttributedString
    var heading: Int?
    var marker: String?
    var depth = 0
    var language: String?

    var source: String {
        var value = String(text.characters)
        // Markdown adds a terminating newline to fenced blocks.
        if value.last == "\n" { value.removeLast() }
        return value
    }

    static func parse(_ markdown: String) -> [ReplyBlock] {
        guard let parsed = try? AttributedString(markdown: markdown) else {
            return [ReplyBlock(id: 0, text: AttributedString(markdown))]
        }
        return parsed.runs[\.presentationIntent].enumerated().map { index, run in
            let (intent, range) = run
            var text = AttributedString(parsed[range])
            text.presentationIntent = nil
            for (style, span) in text.runs[\.inlinePresentationIntent] where style?.contains(.code) == true {
                text[span].font = .system(.body, design: .monospaced)
                text[span].backgroundColor = Color.secondary.opacity(0.12)
            }
            var block = ReplyBlock(id: index, text: text)
            var number: Int?
            for component in intent?.components ?? [] {
                switch component.kind {
                case .header(let level): block.heading = level
                case .codeBlock(let hint): block.language = hint ?? ""
                case .listItem(let ordinal): number = ordinal
                case .orderedList, .unorderedList:
                    if block.marker == nil {
                        if case .orderedList = component.kind {
                            block.marker = "\(number ?? 1)."
                        } else {
                            block.marker = "•"
                        }
                    } else {
                        block.depth += 1
                    }
                default: break
                }
            }
            return block
        }
    }
}

enum SwiftHighlight {
    private static let tokens = try! NSRegularExpression(pattern: #"""
    (//[^\n]*|/\*[\s\S]*?(?:\*/|$))|("(?:\\.|[^"\\\n])*"?)|(@\w+|\b(?:actor|as|async|await|break|case|catch|class|continue|default|defer|do|else|enum|extension|false|fileprivate|for|func|get|guard|if|import|in|init|inout|internal|is|let|mutating|nil|nonisolated|open|private|protocol|public|repeat|return|self|set|some|static|struct|super|switch|throw|throws|true|try|typealias|var|weak|where|while)\b)|(\b[A-Z]\w*)|(\b\d+(?:\.\d+)?\b)|(\b\w+(?=\())
    """#)

    static func render(_ source: String) -> AttributedString {
        let colors: [Color] = [.secondary, .red, .purple, .teal, .indigo, .blue]
        var result = AttributedString(source)
        for match in tokens.matches(in: source, range: NSRange(source.startIndex..., in: source)) {
            guard let group = (1..<match.numberOfRanges).first(where: { match.range(at: $0).location != NSNotFound }),
                  let span = Range(match.range, in: source),
                  let range = Range(span, in: result) else { continue }
            result[range].foregroundColor = colors[group - 1]
        }
        return result
    }
}

struct MarkdownReply: View, Equatable {
    let markdown: String

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(ReplyBlock.parse(markdown)) { block in
                if let language = block.language {
                    CodeBlockView(source: block.source, language: language)
                } else if let level = block.heading {
                    Text(block.text)
                        .font(level == 1 ? .title2 : level == 2 ? .title3 : .headline)
                        .bold()
                        .accessibilityAddTraits(.isHeader)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        if let marker = block.marker { Text(marker).foregroundStyle(.secondary) }
                        Text(block.text)
                    }
                    .padding(.leading, CGFloat(block.depth) * 16)
                }
            }
        }
        .textSelection(.enabled)
    }
}

struct CopyCodeButton: View {
    let source: String
    @State private var copied = false

    static func copy(_ source: String, to board: NSPasteboard) -> Bool {
        board.clearContents()
        return board.setString(source, forType: .string)
    }

    var body: some View {
        Button {
            copied = Self.copy(source, to: .general)
        } label: {
            Label(copied ? "Copied" : "Copy code", systemImage: copied ? "checkmark" : "doc.on.doc")
                .labelStyle(.titleAndIcon)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .fixedSize()
        .help("Copy the entire code block as plain text")
        .task(id: copied) {
            guard copied else { return }
            do { try await Task.sleep(for: .seconds(2)) } catch { return }
            copied = false
        }
        .onChange(of: source) { copied = false }
    }
}

struct CodeBlockView: View {
    let source: String
    let language: String

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(language.isEmpty ? "Code" : language)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                Spacer()
                CopyCodeButton(source: source)
            }
            ScrollView(.horizontal) {
                Text(language.isEmpty || language.lowercased() == "swift"
                     ? SwiftHighlight.render(source) : AttributedString(source))
                    .font(.system(.body, design: .monospaced))
                    .fixedSize()
                    .lineSpacing(3)
                    .textSelection(.enabled)
            }
        }
        .padding(12)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
    }
}
