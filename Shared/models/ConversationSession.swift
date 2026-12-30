import Foundation
struct SessionSummary: Codable {

    var overview: String

    var establishedFacts: [String]

    var activeTopic: String

    init() {
        self.overview = ""
        self.establishedFacts = []
        self.activeTopic = ""
    }
}

struct ConversationSession: Codable, Identifiable {

    let id: ConversationID

    var language: String

    var selectedCode: String

    var wasCleared: Bool?
    var needsExplanation: Bool { messages.isEmpty && wasCleared != true }

    var summary: SessionSummary
    
    var messages: [ChatMessage]

    let createdAt: Date

    var updatedAt: Date

    init(
         id: ConversationID,
         language: String,
         selectedCode: String
     )  {

        self.id = id

        self.language = language

        self.selectedCode = selectedCode

        self.summary = SessionSummary()

        self.messages = []

        self.createdAt = Date()

        self.updatedAt = Date()
    }
}
