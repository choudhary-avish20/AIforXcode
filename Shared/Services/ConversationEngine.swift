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
    
    init() {
        let loaded = store.loadAll()
        for session in loaded {
            sessions[session.id] = session
        }
    }
    
    var hasActiveSession: Bool {
        currentSession != nil
    }
    
    private let store = SessionStore()
    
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
    private(set) var currentID: ConversationID?
    
    
    private var sessions:
    [ConversationID: ConversationSession] = [:]
    
    
    
    func handleSelection(
        _ selection: CodeSelection
    ) throws {

        let id = makeConversationID(for: selection)

        currentID = id

        if let cached = sessions[id] {

            currentSession = cached
            return

        }

        if store.exists(id: id) {

            let session = try store.load(id: id)

            sessions[id] = session
            currentSession = session

            return

        }

        let session = ConversationSession(
            id: id,
            language: selection.language,
            selectedCode: selection.selectedCode
        )

        sessions[id] = session
        currentSession = session

        try store.save(session)
    }
    
    func append(
        role: ChatMessage.Role,
        content: String
    ) throws {

        guard var session = currentSession else {
            return
        }

        session.messages.append(
            ChatMessage(
                role: role,
                content: content
            )
        )

        session.updatedAt = Date()

        sessions[session.id] = session
        currentSession = session

        try store.save(session)
    }
    
    func recentMessages(
        limit: Int = 6
    ) -> [ChatMessage] {
        guard let session = currentSession else {
            return []
        }
        return Array(session.messages.suffix(limit))
    }
    
    func updateSummary(
        _ summary: SessionSummary
    ) throws {

        guard var session = currentSession else {
            return
        }

        session.summary = summary
        session.updatedAt = Date()

        sessions[session.id] = session
        currentSession = session

        try store.save(session)
    }
    
    func currentSummary() -> SessionSummary? {
        currentSession?.summary
    }
    
    func clearConversation() throws {

        guard var session = currentSession else {
            return
        }

        session.messages.removeAll()
        session.summary = SessionSummary()
        session.updatedAt = Date()

        sessions[session.id] = session
        currentSession = session

        try store.save(session)
    }
}
