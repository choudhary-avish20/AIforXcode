import Foundation
import CryptoKit

final class SessionManager {

    private(set) var currentSession: ConversationSession?
    
    func createSession(
        for selection: CodeSelection
    ) {

        let hash = makeHash(
            language: selection.language,
            fileName: selection.fileName,
            code: selection.selectedCode
        )

        currentSession = ConversationSession(
            codeHash: hash,
            language: selection.language,
            selectedCode: selection.selectedCode
        )

    }
    
    private func makeHash(
        language: String,
        fileName: String,
        code: String
    ) -> String {

        let input = "\(language)\n\(fileName)\n\(code)"

        let digest = SHA256.hash(
            data: Data(input.utf8)
        )

        return digest.map {
            String(format: "%02x", $0)
        }.joined()

    }
    
    func appendUserMessage(
        _ text: String
    ) {

        currentSession?.messages.append(
            ChatMessage(
                role: .user,
                content: text
            )
        )

        currentSession?.updatedAt = Date()

    }
    
    func appendAssistantMessage(
        _ text: String
    ) {

        currentSession?.messages.append(
            ChatMessage(
                role: .assistant,
                content: text
            )
        )

        currentSession?.updatedAt = Date()

    }
    
    func recentMessages(
        limit: Int = 4
    ) -> [ChatMessage] {

        Array(
            currentSession?
                .messages
                .suffix(limit)
            ?? []
        )

    }

}
