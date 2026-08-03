import Foundation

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

    let id: UUID

    let codeHash: String

    var language: String

    var selectedCode: String

    var summary: SessionSummary
    
    var messages: [ChatMessage]

    let createdAt: Date

    var updatedAt: Date

    init(
         codeHash: String,
         language: String,
         selectedCode: String
     )  {

        self.id = UUID()

        self.codeHash = codeHash

        self.language = language

        self.selectedCode = selectedCode

        self.summary = SessionSummary()

        self.messages = []

        self.createdAt = Date()

        self.updatedAt = Date()
    }
}
