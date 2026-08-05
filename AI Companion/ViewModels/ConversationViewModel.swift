import Combine
import Foundation

@MainActor
final class ConversationViewModel: ObservableObject {
    
    @Published var selectedCode = ""
    @Published var selectedLanguage = "Swift"
    @Published var response = ""
    @Published var prompt = ""
    @Published var isLoading = false
    
    private let watcher = SelectionWatcher()
    private let conversationEngine = ConversationEngine()
    private let client = OllamaClient()

    init() {
        watcher.onSelectionChanged = { [weak self] selection in
            guard let self else { return }
            self.handleSelection(selection)
        }
        
        watcher.start()
        
        if let initialSelection = watcher.loadCurrentSelection() {
            handleSelection(initialSelection)
        }
    }
    
    private func handleSelection(_ selection: CodeSelection) {
        conversationEngine.handleSelection(selection)
        selectedCode = conversationEngine.currentSession?.selectedCode ?? ""
        selectedLanguage = selection.language.capitalized
        
        if !selectedCode.isEmpty && response.isEmpty {
            Task {
                await generateResponse(userPromptOverride: "")
            }
        }
    }

    func generateResponse(userPromptOverride: String? = nil) async {
        let userPrompt = userPromptOverride ?? prompt.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !selectedCode.isEmpty else {
            return
        }

        if userPromptOverride == nil {
            prompt = ""
        }

        isLoading = true
        defer { isLoading = false }

        do {
            guard let session = conversationEngine.currentSession else {
                return
            }
            let fullPrompt = PromptBuilder.build(
                session: session,
                userPrompt: userPrompt
            )
            
            if !userPrompt.isEmpty {
                try conversationEngine.append(
                    role: .user,
                    content: prompt
                )
            }
            
            response = try await client.generate(prompt: fullPrompt)
            
            try conversationEngine.append(
                role: .assistant,
                content: response
            )
        } catch {
            response = """
            ## Error

            \(error.localizedDescription)
            """
        }
    }

    deinit {
        watcher.stop()
    }
}
