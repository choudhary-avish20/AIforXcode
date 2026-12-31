import AppKit
import SwiftUI

@MainActor
enum MarkdownChecks {
    static let source = "func greet() {\n    let message = \"Hello 👋\"\n\tprint(message) // greeting\n}"
    static let reply = """
    ## Greeting

    1. Use **bold** and *emphasis* with `message`.
       - Nested detail

    ```swift
    \(source)
    ```
    """

    static func verify(_ markdown: String) {
        let blocks = ReplyBlock.parse(markdown)
        precondition(blocks.contains { $0.heading == 2 })
        guard let ordered = blocks.first(where: { $0.marker == "1." }) else { fatalError("Missing ordered list") }
        precondition(blocks.contains { $0.marker == "•" && $0.depth == 1 })
        let styles = ordered.text.runs.compactMap { $0.inlinePresentationIntent }
        precondition(styles.contains(.stronglyEmphasized) && styles.contains(.emphasized) && styles.contains(.code))
        guard let code = blocks.last, code.language == "swift" else { fatalError("Missing Swift block") }
        precondition(code.source == source)
        let highlighted = SwiftHighlight.render(code.source)
        precondition(String(highlighted.characters) == source)
        precondition(highlighted.runs.filter { $0.foregroundColor != nil }.count >= 5)
        let board = NSPasteboard.withUniqueName()
        defer { board.releaseGlobally() }
        precondition(CopyCodeButton.copy(code.source, to: board))
        precondition(board.string(forType: .string) == source)
        let selection = "\n  " + source + "\n"
        precondition(CopyCodeButton.copy(selection, to: board))
        precondition(board.string(forType: .string) == selection)
    }

    static func streaming() {
        let partial = "```swift\nfunc greet() {\n    let"
        precondition(ReplyBlock.parse(partial).last?.source == "func greet() {\n    let")
        for end in reply.indices {
            _ = ReplyBlock.parse(String(reply[..<end]))
        }
        verify(reply)
    }
}
