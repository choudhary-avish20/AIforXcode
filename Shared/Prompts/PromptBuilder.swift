import Foundation
enum PromptBuilder {

    private static func buildConversationContext(
        from session: ConversationSession
    ) -> String {

        let recent = session.messages.suffix(4)

        return recent.map { message in

            """
            \(message.role == .user ? "User" : "Assistant"):
            \(message.content)
            """

        }
        .joined(separator: "\n\n")
    }
    
    private static func buildSummary(
        from session: ConversationSession
    ) -> String {

        """
        Overview:
        \(session.summary.overview)

        Established Facts:
        \(session.summary.establishedFacts.joined(separator: "\n- "))

        Active Topic:
        \(session.summary.activeTopic)
        """
    }
    
    static func build(
        session: ConversationSession,
        userPrompt: String
    ) -> String {

        let question = userPrompt
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if question.isEmpty {
            return buildAnalysisPrompt(code: session)
        } else {
            return buildFollowUpPrompt(
                code: session,
                question: question
            )
        }
    }

//     MARK: - Initial Analysis

    private static func buildAnalysisPrompt(
        code: ConversationSession
    ) -> String {
        
        let summary = buildSummary(from: code)
        let context = buildConversationContext(from: code)
        
        return """
        You are an expert Swift programming assistant.

        Analyze the selected code and provide a clear explanation of its functionality, structure, key concepts, and complexity.

        ----------------------------
        Selected Code
        ----------------------------

        \(code.selectedCode)

        ----------------------------
        Conversation Summary
        ----------------------------

        \(summary)

        ----------------------------
        Recent Conversation
        ----------------------------

        \(context.isEmpty ? "(No previous conversation)" : context)
        """
    }

    // MARK: - Follow-up Question

    private static func buildFollowUpPrompt(
        code: ConversationSession,
        question: String
    ) -> String {

        let context = buildConversationContext(from: code)

        return """
        You are AI Companion, an expert Swift development assistant integrated into Xcode.

        The developer has already received an explanation of this code.

        They are now asking a FOLLOW-UP QUESTION.

        Your job is to answer ONLY the user's question.

        Do NOT repeat the full explanation.

        Keep your answer concise, practical, and focused.

        Selected Code:

        ```swift
        \(code.selectedCode)
        ```

        Recent Conversation:
        \(context.isEmpty ? "(No previous context)" : context)

        User Question:

        \(question)
        """
    }
}
