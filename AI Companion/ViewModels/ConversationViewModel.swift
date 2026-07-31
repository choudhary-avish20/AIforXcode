import Combine
import Foundation

@MainActor
final class ConversationViewModel: ObservableObject {
    
    @Published var selectedCode = """
        func greet() {
            print("Hello")
        }
        """

    @Published var response = ""

    @Published var prompt = ""

    @Published var isLoading = false
    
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

}
