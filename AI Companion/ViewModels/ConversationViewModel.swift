import Combine
import Foundation

final class ConversationViewModel: ObservableObject {
    
    init() {

        watcher.onSelectionChanged = { [weak self] selection in
            guard let self else { return }

            self.selectedCode = selection.selectedCode
        }

        if let selection = watcher.loadCurrentSelection() {
            selectedCode = selection.selectedCode
        }

        watcher.start()
    }
    
    @Published var selectedCode = ""
    @Published var response = ""
    @Published var prompt = ""
    @Published var isLoading = false
    
    private let watcher = SelectionWatcher()
    private let client = OllamaClient()

    func generateResponse() async {

        let userPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !selectedCode.isEmpty, !userPrompt.isEmpty else {
            return
        }

        // Clear immediately so the field empties as soon as send/enter is triggered.
        prompt = ""

        isLoading = true
        defer { isLoading = false }

        do {

            let fullPrompt = PromptBuilder.build(
                code: selectedCode,
                userPrompt: userPrompt
            )
            response = try await client.generate(prompt: fullPrompt)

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
