import Combine
import Foundation

@MainActor
final class ConversationViewModel: ObservableObject {
    @Published private(set) var editorInvocation = 0
    @Published private(set) var selectedCode = ""
    @Published private(set) var selectedLanguage = "Swift"
    @Published private(set) var entries: [String] = []
    @Published private(set) var history: [ConversationSession] = []
    @Published private(set) var activeID: ConversationID?
    private var drafts: [ConversationID: String] = [:]
    @Published var prompt = ""
    @Published private(set) var isLoading = false

    private let watcher: SelectionWatcher?
    private let engine: ConversationEngine
    typealias Generator = @MainActor (String, String, (String) -> Void) async throws -> String
    private let generate: Generator
    private var partials: [ConversationID: String] = [:]
    @Published private(set) var partial = ""
    @Published private(set) var models: [String] = []
    @Published private(set) var selectedModel = ""
    enum Connection {
        case checking, offline, empty, connected
    }

    @Published private(set) var connection = Connection.checking
    @Published private(set) var refreshing = false
    @Published private(set) var needsSetup: Bool
    private let preferences: UserDefaults
    private let loadModels: () async throws -> [String]

    var status: String {
        switch connection {
        case .checking: return "Checking Ollama…"
        case .offline: return "Ollama offline. Start Ollama and refresh."
        case .empty: return "No local models. Run ollama pull \(AIConfiguration.defaultModel)"
        case .connected: return "Connected"
        }
    }

    func finishSetup() {
        preferences.set(true, forKey: "didFinishSetup")
        needsSetup = false
    }

    var canSend: Bool { !selectedModel.isEmpty && !isLoading && !selectedCode.isEmpty }

    func chooseModel(_ name: String) {
        guard models.contains(name) else { return }
        selectedModel = name
        preferences.set(name, forKey: "ollamaModel")
        explainIfNeeded()
    }

    private var awaitingExplanation = false

    private func explainIfNeeded() {
        guard awaitingExplanation, canSend, let session = engine.currentSession,
              session.needsExplanation, retryNotice == nil else { return }
        awaitingExplanation = false
        request(session, action: .explain)
    }

    func refreshModels() async {
        guard !refreshing else { return }
        refreshing = true
        defer { refreshing = false }
        do {
            let names = try await loadModels()
            let preferred = preferences.string(forKey: "ollamaModel") ?? AIConfiguration.defaultModel
            let previous = selectedModel
            models = names
            selectedModel = names.contains(preferred) ? preferred : ""
            connection = names.isEmpty ? .empty : .connected
            if previous.isEmpty { explainIfNeeded() }
        } catch {
            guard !Task.isCancelled else { return }
            models = []
            selectedModel = ""
            connection = .offline
        }
    }

    private struct Request {
        let input: String
        let prefix: String
    }

    private var pending: [ConversationID: Task<Void, Never>] = [:]
    private var requests: [ConversationID: Request] = [:]
    private var notices: [ConversationID: String] = [:]
    @Published private(set) var retryNotice: String?

    @Published var deletionError: String?

    func clearConversation(for code: String) {
        guard code == selectedCode, let id = engine.currentID else { return }
        do {
            try engine.clearConversation()
            pending.removeValue(forKey: id)?.cancel()
            partials[id] = nil
            requests[id] = nil
            notices[id] = nil
            prompt = ""
            render()
        } catch {
            deletionError = error.localizedDescription
        }
    }

    func deleteAllHistory() {
        do {
            try watcher?.clearSelection()
        } catch {
            deletionError = error.localizedDescription
            return
        }
        pending.values.forEach { $0.cancel() }
        pending.removeAll()
        drafts.removeAll()
        requests.removeAll()
        partials.removeAll()
        notices.removeAll()
        do {
            try engine.deleteAll()
        } catch {
            deletionError = "Some files may remain. Try deleting again. \(error.localizedDescription)"
        }
        selectedCode = ""
        selectedLanguage = "Swift"
        prompt = ""
        render()
    }

    func stop() {
        guard let id = engine.currentID, let task = pending.removeValue(forKey: id) else { return }
        task.cancel()
        partials[id] = nil
        notices[id] = "Response stopped."
        render()
    }

    @discardableResult
    func retry() -> Task<Void, Never>? {
        guard let id = engine.currentID, let request = requests[id], canSend else { return nil }
        return start(request, for: id)
    }


    convenience init() {
        self.init(engine: ConversationEngine(), watcher: SelectionWatcher(), initialModel: "") {
            try await OllamaClient().generate(prompt: $0, model: $1, onUpdate: $2)
        }
        // Keep the menu status current even after the window closes.
        Task { [weak self] in
            while self != nil && !Task.isCancelled {
                await self?.refreshModels()
                try? await Task.sleep(for: .seconds(15))
            }
        }
    }

    init(engine: ConversationEngine, watcher: SelectionWatcher?,
         initialModel: String? = nil,
         preferences: UserDefaults = .standard,
         loadModels: @escaping () async throws -> [String] = { try await OllamaClient().installedModels() },
         generate: @escaping Generator) {
        self.preferences = preferences
        self.needsSetup = !preferences.bool(forKey: "didFinishSetup")
        self.loadModels = loadModels
        self.engine = engine
        history = engine.history
        self.selectedModel = initialModel ?? AIConfiguration.defaultModel
        self.generate = generate
        self.watcher = watcher
        watcher?.onSelectionChanged = { [weak self] selection in
            // Only live editor events should request focus, including repeated snippets.
            guard let self, !selection.selectedCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            self.handleSelection(selection)
            self.editorInvocation += 1
        }
        watcher?.start()
        if let selection = watcher?.loadCurrentSelection() {
            handleSelection(selection)
        }
    }

    func resume(_ id: ConversationID) {
        guard let chat = history.first(where: { $0.id == id }) else { return }
        let selection = CodeSelection(language: chat.language, fileName: "", selectedCode: chat.selectedCode,
                                      timestamp: Date(), projectName: nil)
        handleSelection(selection, automatic: false)
    }

    @discardableResult
    func handleSelection(_ selection: CodeSelection, automatic: Bool = true) -> Task<Void, Never>? {
        guard !selection.selectedCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let previous = engine.currentID
        do {
            try engine.handleSelection(selection)
        } catch {
            render(error: error)
            return nil
        }
        guard let session = engine.currentSession else { return nil }
        if previous != session.id {
            if let previous { drafts[previous] = prompt }
            prompt = drafts.removeValue(forKey: session.id) ?? ""
        }
        selectedCode = session.selectedCode
        selectedLanguage = session.language.capitalized
        render()
        awaitingExplanation = automatic && session.needsExplanation && selectedModel.isEmpty
        return automatic && session.needsExplanation && retryNotice == nil ? request(session, action: .explain) : nil
    }

    @discardableResult
    func send() -> Task<Void, Never>? {
        let question = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let session = engine.currentSession, !question.isEmpty else { return nil }
        return request(session, question: question)
    }

    @discardableResult
    func run(_ action: ReadingAction) -> Task<Void, Never>? {
        guard let session = engine.currentSession else { return nil }
        return request(session, action: action, question: action.suggestion)
    }

    @discardableResult
    private func request(_ session: ConversationSession, action: ReadingAction? = nil, question: String = "") -> Task<Void, Never>? {
        let id = session.id
        guard canSend else { return nil }
        let instruction = action?.instruction ?? "Answer this follow-up concisely: \(question)"
        let input = PromptBuilder.build(session: session, instruction: instruction)
        do {
            if !question.isEmpty {
                try engine.append(to: id, role: .user, content: question)
                if action == nil { prompt = "" }
            }
        } catch {
            render(error: error)
            return nil
        }
        let prefix = action.map { "**\($0.rawValue)**\n\n" } ?? ""
        return start(Request(input: input, prefix: prefix), for: id)
    }

    private func start(_ request: Request, for id: ConversationID) -> Task<Void, Never> {
        let model = selectedModel
        requests[id] = request
        notices[id] = nil
        let task = Task {
            // Stop can be followed immediately by Retry, before the old stream unwinds.
            guard !Task.isCancelled else { return }
            do {
                let answer = try await generate(request.input, model) { text in
                    guard !Task.isCancelled else { return }
                    let entry = request.prefix + text
                    self.partials[id] = entry
                    if self.engine.currentID == id { self.partial = entry }
                }
                guard !Task.isCancelled else { return }
                try engine.append(to: id, role: .assistant, content: request.prefix + answer)
                requests[id] = nil
            } catch {
                guard !Task.isCancelled else { return }
                notices[id] = error.localizedDescription
            }
            partials[id] = nil
            pending[id] = nil
            if engine.currentID == id { render() } else { history = engine.history }
        }
        pending[id] = task
        render()
        return task
    }

    private func render(error: Error? = nil) {
        history = engine.history
        activeID = engine.currentID
        partial = engine.currentID.flatMap { partials[$0] } ?? ""
        isLoading = engine.currentID.flatMap { pending[$0] } != nil
        retryNotice = engine.currentID.flatMap { notices[$0] }
        var entries = engine.currentSession?.messages.map {
            $0.role == .user ? "**You:** \($0.content)" : $0.content
        } ?? []
        if let error { entries.append("**Error:** \(error.localizedDescription)") }
        self.entries = entries
    }

}
