import Foundation

@main
@MainActor
struct Recovery {
    static func selection(_ code: String, file: String = "Current.swift") -> CodeSelection {
        CodeSelection(language: "swift", fileName: file, selectedCode: code, timestamp: Date(), projectName: nil)
    }

    static func relaunch(_ phase: String, root: URL) async throws {
        let a = selection("let a = 1")
        let b = selection("let b = 2")
        let file = root.appendingPathComponent("selection.json")
        let store = SessionStore(directory: root.appendingPathComponent("Sessions"))
        let engine = ConversationEngine(store: store)
        let watcher = SelectionWatcher(url: file)
        let model = ConversationViewModel(engine: engine, watcher: watcher) { input, _, _ in
            input.contains(b.selectedCode) ? MarkdownChecks.reply : "answer"
        }
        switch phase {
        case "clear":
            await model.handleSelection(a)?.value
            await model.handleSelection(b)?.value
            model.handleSelection(a)
            model.clearConversation(for: a.selectedCode)
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            try encoder.encode(a).write(to: file)
        case "delete":
            precondition(model.selectedCode == a.selectedCode && !model.isLoading && model.entries.isEmpty)
            model.prompt = "fresh"
            await model.send()?.value
            precondition(model.entries == ["**You:** fresh", "answer"])
            precondition(model.history.count == 2)
            let original = model.activeID!
            model.prompt = "draft"
            model.resume(model.history.first { $0.selectedCode == b.selectedCode }!.id)
            precondition(model.entries.count == 1 && model.prompt.isEmpty)
            MarkdownChecks.verify(model.entries[0])
            model.resume(original)
            precondition(model.prompt == "draft" && !model.isLoading)
            model.deleteAllHistory()
            precondition(model.deletionError == nil)
        case "recover":
            precondition(model.history.isEmpty && store.loadAll().isEmpty && watcher.loadCurrentSelection() == nil && model.selectedCode.isEmpty)
            await model.handleSelection(a)?.value
            precondition(model.entries == ["**Explain**\n\nanswer"])
            try FileManager.default.removeItem(at: file)
            try store.deleteAll()
        default: fatalError("Unknown test phase")
        }
        watcher.stop()
    }

    static func checkSetup(store: SessionStore) async {
        let suite = "AICompanionTests." + UUID().uuidString
        let preferences = UserDefaults(suiteName: suite)!
        defer { preferences.removePersistentDomain(forName: suite) }
        var installed: [String]?
        func launch() -> ConversationViewModel {
            ConversationViewModel(engine: ConversationEngine(store: store), watcher: nil,
                                  initialModel: "", preferences: preferences, loadModels: {
                guard let installed else { throw URLError(.cannotConnectToHost) }
                return installed
            }) { _, _, _ in fatalError("Setup must not send a test prompt") }
        }
        let model = launch()
        precondition(model.needsSetup && model.connection == .checking)
        await model.refreshModels()
        precondition(model.connection == .offline && !model.canSend)
        model.finishSetup()
        let skipped = launch()
        precondition(!skipped.needsSetup)
        installed = []
        await skipped.refreshModels()
        precondition(skipped.connection == .empty && skipped.selectedModel.isEmpty)
        installed = ["local:test", AIConfiguration.defaultModel]
        await skipped.refreshModels()
        precondition(skipped.connection == .connected && skipped.selectedModel == AIConfiguration.defaultModel)
        skipped.chooseModel("local:test")
        skipped.deleteAllHistory()
        let reopened = launch()
        await reopened.refreshModels()
        precondition(!reopened.needsSetup && reopened.selectedModel == "local:test")
        installed = [AIConfiguration.defaultModel]
        await reopened.refreshModels()
        precondition(reopened.selectedModel.isEmpty)
        print("First launch, offline setup, model selection and saved preferences passed")
    }

    static func main() async throws {
        if CommandLine.arguments.count == 3 {
            return try await relaunch(CommandLine.arguments[1], root: URL(fileURLWithPath: CommandLine.arguments[2]))
        }
        MarkdownChecks.streaming()
        let tags = #"{"models":[{"name":"qwen3:1.7b","capabilities":["completion"]},{"name":"embeddinggemma","capabilities":["embedding"]},{"name":"remote","remote_host":"example"},{"name":"other:cloud"}]}"#
        let list = try JSONDecoder().decode(ModelList.self, from: Data(tags.utf8))
        precondition(list.localNames == ["qwen3:1.7b"])
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = SessionStore(directory: directory)
        await checkSetup(store: store)
        var delayed: CheckedContinuation<String, Never>?
        let model = ConversationViewModel(engine: ConversationEngine(store: store), watcher: nil) { input, _, update in
            if input.contains("first question") {
                update("first")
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
        precondition(model.partial == "first")
        precondition(store.loadAll().first?.messages.last?.role == .user)
        precondition(model.handleSelection(selection("  ")) == nil && model.isLoading)
        await model.handleSelection(b)?.value
        precondition(model.partial.isEmpty && model.entries == ["**Explain**\n\nexplain B"] && !model.isLoading)
        model.resume(model.history.first { $0.selectedCode == a.selectedCode }!.id)
        precondition(model.isLoading && model.partial == "first")
        model.resume(model.history.first { $0.selectedCode == b.selectedCode }!.id)
        precondition(model.partial.isEmpty && !model.isLoading)
        model.prompt = "second question"
        await model.send()?.value
        let before = model.entries
        delayed!.resume(returning: "first answer")
        await first.value
        precondition(model.entries == before && !model.isLoading)

        let engine = ConversationEngine(store: SessionStore(directory: directory))
        let reopened = ConversationViewModel(engine: engine, watcher: nil) { _, _, _ in fatalError("Unexpected regeneration") }
        precondition(reopened.handleSelection(selection(a.selectedCode, file: "Other.swift")) == nil)
        precondition(engine.currentSession?.messages.map(\.content) == ["**Explain**\n\nexplain A", "first question", "first answer"])
        precondition(reopened.entries.contains("**You:** first question") && reopened.entries.contains("first answer"))
        precondition(reopened.handleSelection(b) == nil && reopened.entries == before)
        precondition(engine.currentSession?.messages.map(\.content) == ["**Explain**\n\nexplain B", "second question", "second answer"])
        let actions = ConversationViewModel(engine: engine, watcher: nil) { input, _, update in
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
        precondition(saved.messages.suffix(4).map(\.content) == [ReadingAction.walkthrough.suggestion, "**Walkthrough**\n\nsteps", ReadingAction.review.suggestion, "**Review**\n\nfindings"])
        var failed = false
        let interrupted = ConversationViewModel(engine: engine, watcher: nil) { _, _, update in
            if failed { return MarkdownChecks.reply }
            failed = true
            update("```swift\n    let unfinished")
            throw URLError(.networkConnectionLost)
        }
        interrupted.handleSelection(b)
        await interrupted.run(.review)?.value
        precondition(interrupted.partial.isEmpty && !interrupted.isLoading)
        let after = try store.load(id: engine.currentID!)
        precondition(after.messages.count == saved.messages.count + 1)
        precondition(interrupted.retryNotice != nil)
        await interrupted.retry()?.value
        precondition(interrupted.retryNotice == nil && interrupted.entries.last == "**Review**\n\n" + MarkdownChecks.reply)

        var original: String?
        delayed = nil
        let stopping = ConversationViewModel(engine: engine, watcher: nil) { input, _, update in
            if let original {
                precondition(original == input)
                return "retried answer"
            }
            original = input
            update("```swift\n    let partial")
            let late = await withCheckedContinuation { delayed = $0 }
            update(late)
            return late
        }
        stopping.handleSelection(b)
        stopping.prompt = "only once"
        let cancelled = stopping.send()!
        while delayed == nil { await Task.yield() }
        stopping.stop()
        precondition(!stopping.isLoading && stopping.partial.isEmpty)
        stopping.handleSelection(a)
        precondition(stopping.retryNotice == nil && stopping.retry() == nil)
        stopping.handleSelection(b)
        await stopping.retry()?.value
        delayed!.resume(returning: "late answer")
        await cancelled.value
        precondition(stopping.partial.isEmpty && stopping.retryNotice == nil)
        let final = try store.load(id: engine.currentID!)
        precondition(final.messages.count == saved.messages.count + 4)
        precondition(final.messages.suffix(2).map(\.content) == ["only once", "retried answer"])
        let selectionURL = directory.appendingPathComponent("selection.tmp")
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(b).write(to: selectionURL)
        let watcher = SelectionWatcher(url: selectionURL)
        delayed = nil
        let history = ConversationViewModel(engine: engine, watcher: watcher) { _, _, update in
            update("in flight")
            return await withCheckedContinuation { delayed = $0 }
        }
        let bID = engine.currentID!
        history.clearConversation(for: b.selectedCode)
        let cleared = try store.load(id: bID)
        precondition(cleared.messages.isEmpty && history.entries.isEmpty && history.selectedCode == b.selectedCode)
        history.handleSelection(a)
        precondition(history.entries.contains("first answer"))
        let late = history.run(.review)!
        while delayed == nil { await Task.yield() }
        history.prompt = "unsent"
        history.deleteAllHistory()
        delayed!.resume(returning: "must not be saved")
        await late.value
        precondition(history.deletionError == nil && history.selectedCode.isEmpty && history.prompt.isEmpty)
        precondition(history.entries.isEmpty && !history.isLoading && history.partial.isEmpty)
        precondition(!store.exists(id: bID) && store.loadAll().isEmpty)
        precondition(SelectionWatcher(url: selectionURL).loadCurrentSelection() == nil)
        let retained = try Data(contentsOf: selectionURL)
        precondition(retained.isEmpty)
        let fresh = ConversationEngine(store: SessionStore(directory: directory))
        try fresh.handleSelection(a)
        precondition(fresh.currentSession?.messages.isEmpty == true)

        precondition(history.editorInvocation == 0)
        let handoff = ConversationViewModel(engine: fresh, watcher: watcher) { _, _, _ in "ready" }
        precondition(handoff.editorInvocation == 0)
        watcher.onSelectionChanged?(selection("  "))
        precondition(handoff.editorInvocation == 0)
        for _ in 0..<2 {
            let before = handoff.editorInvocation
            try encoder.encode(b).write(to: selectionURL)
            for _ in 0..<100 where handoff.editorInvocation == before {
                try await Task.sleep(for: .milliseconds(20))
            }
            precondition(handoff.editorInvocation > before && handoff.selectedCode == b.selectedCode)
        }
        let beforeResume = handoff.editorInvocation
        handoff.resume(handoff.history.first { $0.selectedCode == a.selectedCode }!.id)
        precondition(handoff.editorInvocation == beforeResume)
        watcher.stop()
        print("Recovery, actions, streaming, cancellation, retry and history deletion passed")
    }
}
