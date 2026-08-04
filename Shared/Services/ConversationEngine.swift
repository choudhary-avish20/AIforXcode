import Foundation
import Combine
import CryptoKit

struct ConversationID: Hashable, Codable, CustomStringConvertible {
    let rawValue: String
    var description: String {
            rawValue
        }
}

@MainActor
final class ConversationEngine: ObservableObject {
    
    private func makeConversationID(
        for selection: CodeSelection
    ) -> ConversationID {

        let input = """
        \(selection.language)
        \(selection.fileName)
        \(selection.selectedCode)
        """

        let digest = SHA256.hash(
            data: Data(input.utf8)
        )

        let hash = digest.map {
            String(format: "%02x", $0)
        }.joined()

        return ConversationID(rawValue: hash)
    }
    
    @Published
    private(set) var currentSession: ConversationSession?
    
    private var sessions:
    [ConversationID: ConversationSession] = [:]
    
    func handleSelection(
        _ selection: CodeSelection
    ) {
        let id = makeConversationID(for: selection)

        if let existing = sessions[id] {

            currentSession = existing
            return

        }

        let session = ConversationSession(
                id: id,
                language: selection.language,
                selectedCode: selection.selectedCode
        )

        sessions[id] = session
        currentSession = session
    }
    
    func appendUserMessage(_ text: String) {

        guard var session = currentSession else { return }

        session.messages.append(
            ChatMessage(
                role: .user,
                content: text
            )
        )

        session.updatedAt = Date()

        sessions[session.id] = session
        currentSession = session
    }

    
    func appendAssistantMessage(_ text: String) {

        guard var session = currentSession else { return }

        session.messages.append(
            ChatMessage(
                role: .assistant,
                content: text
            )
        )

        session.updatedAt = Date()

        sessions[session.id] = session
        currentSession = session
    }
    
    func recentMessages(
        limit: Int = 4
    ) -> [ChatMessage] {
        guard let session = currentSession else {
            return []
        }
        return Array(session.messages.suffix(limit))
    }
    
    func updateSummary(){}
    
    func clearConversation() {

        guard var session = currentSession else {
            return
        }

        session.messages.removeAll()

        sessions[session.id] = session

        currentSession = session
    }
    
}
