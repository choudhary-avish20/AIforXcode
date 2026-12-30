import Foundation

@main
@MainActor
struct Recovery {
    static func selection(_ code: String, file: String = "Current.swift") -> CodeSelection {
        CodeSelection(language: "swift", fileName: file, selectedCode: code, timestamp: Date(), projectName: nil)
    }

    static func main() async throws {
        let tags = #"{"models":[{"name":"qwen3:1.7b","capabilities":["completion"]},{"name":"embeddinggemma","capabilities":["embedding"]},{"name":"remote","remote_host":"example"},{"name":"other:cloud"}]}"#
        let list = try JSONDecoder().decode(ModelList.self, from: Data(tags.utf8))
        precondition(list.localNames == ["qwen3:1.7b"])
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = SessionStore(directory: directory)
        var delayed: CheckedContinuation<String, Never>?
        let model = ConversationViewModel(engine: ConversationEngine(store: store), watcher: nil) { input, _ in
            if input.contains("first question") {
                return await withCheckedContinuation { delayed = $0 }
            }
            if input.contains("second question") { return "second answer" }
            return input.contains("let a") ? "explain A" : "explain B"
        }
        let a = selection("let a = 1")
        let b = selection("let b = 2")
        await model.handleSelection(a)?.value
        model.prompt = "  first question  "
        let first = model.send()!
        while delayed == nil { await Task.yield() }
        precondition(model.handleSelection(selection("  ")) == nil && model.isLoading)
        await model.handleSelection(b)?.value
        precondition(model.entries == ["**Explain**\n\nexplain B"] && !model.isLoading)
        precondition(model.handleSelection(a) == nil && model.isLoading)
        precondition(model.handleSelection(b) == nil)
        model.prompt = "second question"
        await model.send()?.value
        let before = model.entries
        delayed!.resume(returning: "first answer")
        await first.value
        precondition(model.entries == before && !model.isLoading)

        let engine = ConversationEngine(store: SessionStore(directory: directory))
        let reopened = ConversationViewModel(engine: engine, watcher: nil) { _, _ in fatalError("Unexpected regeneration") }
        precondition(reopened.handleSelection(selection(a.selectedCode, file: "Other.swift")) == nil)
        precondition(engine.currentSession?.messages.map(\.content) == ["**Explain**\n\nexplain A", "first question", "first answer"])
        precondition(reopened.entries.contains("**You:** first question") && reopened.entries.contains("first answer"))
        precondition(reopened.handleSelection(b) == nil && reopened.entries == before)
        precondition(engine.currentSession?.messages.map(\.content) == ["**Explain**\n\nexplain B", "second question", "second answer"])
        let actions = ConversationViewModel(engine: engine, watcher: nil) { input, _ in
            precondition(input.contains(b.selectedCode) && !input.contains(a.selectedCode))
            precondition(input.contains("second question"))
            if input.hasSuffix(ReadingAction.walkthrough.instruction) { return "steps" }
            precondition(input.hasSuffix(ReadingAction.review.instruction) && input.contains("steps"))
            return "findings"
        }
        actions.handleSelection(b)
        actions.prompt = "draft"
        await actions.run(.walkthrough)?.value
        await actions.run(.review)?.value
        precondition(actions.prompt == "draft")
        let saved = try store.load(id: engine.currentID!)
        precondition(saved.messages.suffix(2).map(\.content) == ["**Walkthrough**\n\nsteps", "**Review**\n\nfindings"])
        print("Conversation recovery and reading actions passed")
    }
}
