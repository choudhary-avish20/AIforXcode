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
    
    convenience init() { self.init(store: SessionStore()) }

    init(store: SessionStore) {
        self.store = store
        let loaded = store.loadAll()
        for session in loaded {
            sessions[session.id] = session
        }
    }
    
    var hasActiveSession: Bool {
        currentSession != nil
    }
    
    private let store: SessionStore
    
    private func makeConversationID(
        for selection: CodeSelection
    ) -> ConversationID {

        // Preserve IDs from the original extension while ignoring file and project metadata.
        let input = "swift\nCurrent.swift\n\(selection.selectedCode)"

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
    var currentID: ConversationID? { currentSession?.id }
    private var sessions: [ConversationID: ConversationSession] = [:]

    var history: [ConversationSession] {
        sessions.values.sorted {
            if $0.updatedAt == $1.updatedAt { return $0.id.rawValue < $1.id.rawValue }
            return $0.updatedAt > $1.updatedAt
        }
    }

    func handleSelection(_ selection: CodeSelection) throws {
        let id = makeConversationID(for: selection)
        if let cached = sessions[id] {
            currentSession = cached
            return
        }

        let session: ConversationSession
        if store.exists(id: id) {
            session = try store.load(id: id)
        } else {
            session = ConversationSession(id: id, language: selection.language, selectedCode: selection.selectedCode)
            try store.save(session)
        }
        sessions[id] = session
        currentSession = session
    }

    func append(to id: ConversationID, role: ChatMessage.Role, content: String) throws {
        guard var session = sessions[id] else { throw CocoaError(.fileNoSuchFile) }
        session.messages.append(ChatMessage(role: role, content: content))
        session.updatedAt = Date()
        try store.save(session)
        sessions[id] = session
        if currentID == id {
            currentSession = session
        }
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
        session.wasCleared = true
        session.summary = SessionSummary()
        session.updatedAt = Date()

        try store.save(session)
        sessions[session.id] = session
        currentSession = session
    }

    func deleteAll() throws {
        defer {
            sessions.removeAll()
            currentSession = nil
        }
        try store.deleteAll()
    }
}
