import Combine
import Foundation

@MainActor
final class ConversationViewModel: ObservableObject {
    @Published private(set) var selectedCode = ""
    @Published private(set) var selectedLanguage = "Swift"
    @Published private(set) var entries: [String] = []
    @Published var prompt = ""
    @Published private(set) var isLoading = false

    private let watcher: SelectionWatcher?
    private let engine: ConversationEngine
    private let generate: (String, String) async throws -> String
    @Published private(set) var models: [String] = []
    @Published private(set) var selectedModel = ""
    @Published private(set) var status = "Checking Ollama…"
    private var refreshing = false
    var canSend: Bool { !selectedModel.isEmpty && !isLoading && !selectedCode.isEmpty }

    func chooseModel(_ name: String) {
        guard models.contains(name) else { return }
        selectedModel = name
        UserDefaults.standard.set(name, forKey: "ollamaModel")
        explainIfNeeded()
    }

    private func explainIfNeeded() {
        if engine.currentSession?.messages.isEmpty == true && canSend {
            run(.explain)
        }
    }

    func refreshModels() async {
        guard !refreshing else { return }
        refreshing = true
        defer { refreshing = false }
        do {
            let names = try await OllamaClient().installedModels()
            let preferred = UserDefaults.standard.string(forKey: "ollamaModel") ?? AIConfiguration.defaultModel
            let previous = selectedModel
            models = names
            selectedModel = names.contains(preferred) ? preferred : ""
            status = names.isEmpty ? "No local models. Run ollama pull qwen3:1.7b" : "Connected"
            if previous.isEmpty { explainIfNeeded() }
        } catch {
            guard !Task.isCancelled else { return }
            models = []
            selectedModel = ""
            status = "Ollama offline. Start Ollama and refresh."
        }
    }
    private var pending: Set<ConversationID> = []

    convenience init() {
        self.init(engine: ConversationEngine(), watcher: SelectionWatcher(), initialModel: "") {
            try await OllamaClient().generate(prompt: $0, model: $1)
        }
    }

    init(engine: ConversationEngine, watcher: SelectionWatcher?,
         initialModel: String = AIConfiguration.defaultModel,
         generate: @escaping (String, String) async throws -> String) {
        self.engine = engine
        self.selectedModel = initialModel
        self.generate = generate
        self.watcher = watcher
        watcher?.onSelectionChanged = { [weak self] selection in
            self?.handleSelection(selection)
        }
        watcher?.start()
        if let selection = watcher?.loadCurrentSelection() {
            handleSelection(selection)
        }
    }

    @discardableResult
    func handleSelection(_ selection: CodeSelection) -> Task<Void, Never>? {
        guard !selection.selectedCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let previous = engine.currentID
        do {
            try engine.handleSelection(selection)
        } catch {
            render(error: error)
            return nil
        }
        guard let session = engine.currentSession else { return nil }
        if previous != session.id { prompt = "" }
        selectedCode = session.selectedCode
        selectedLanguage = session.language.capitalized
        render()
        return session.messages.isEmpty ? run(.explain) : nil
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
        return request(session, action: action)
    }

    private func request(_ session: ConversationSession, action: ReadingAction? = nil, question: String = "") -> Task<Void, Never>? {
        let id = session.id
        let model = selectedModel
        guard !model.isEmpty, pending.insert(id).inserted else { return nil }
        let instruction = action?.instruction ?? "Answer this follow-up concisely: \(question)"
        let input = PromptBuilder.build(session: session, instruction: instruction)
        do {
            if !question.isEmpty {
                try engine.append(to: id, role: .user, content: question)
                prompt = ""
            }
        } catch {
            pending.remove(id)
            render(error: error)
            return nil
        }
        render()
        return Task {
            var failure: Error?
            do {
                let answer = try await generate(input, model)
                let entry = action.map { "**\($0.rawValue)**\n\n\(answer)" } ?? answer
                try engine.append(to: id, role: .assistant, content: entry)
            } catch {
                failure = error
            }
            pending.remove(id)
            if engine.currentID == id { render(error: failure) }
        }
    }

    private func render(error: Error? = nil) {
        isLoading = engine.currentID.map { pending.contains($0) } ?? false
        var entries = engine.currentSession?.messages.map {
            $0.role == .user ? "**You:** \($0.content)" : $0.content
        } ?? []
        if let error { entries.append("**Error:** \(error.localizedDescription)") }
        self.entries = entries
    }

}
