import Foundation

struct ChatMessage: Codable, Identifiable {

    enum Role: String, Codable {
        case system
        case user
        case assistant
    }

    let id: UUID
    let role: Role
    let content: String
    let timestamp: Date

    init(
        role: Role,
        content: String
    ) {
        self.id = UUID()
        self.role = role
        self.content = content
        self.timestamp = Date()
    }
}
