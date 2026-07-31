import Foundation
enum PromptBuilder {

    static func build(
        code: String,
        userPrompt: String
    ) -> String {

        let question = userPrompt
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if question.isEmpty {
            return buildAnalysisPrompt(code: code)
        } else {
            return buildFollowUpPrompt(
                code: code,
                question: question
            )
        }
    }

    // MARK: - Initial Analysis

    private static func buildAnalysisPrompt(
        code: String
    ) -> String {

        """
        You are AI Companion, an expert Swift development assistant integrated into Xcode.

        Analyze the selected Swift code.

        Respond using GitHub-flavored Markdown.

        Structure your response using exactly these sections:

        ## Overview
        Briefly summarize what the code does.

        ## Explanation
        Explain how it works.

        ## Complexity
        Mention time and space complexity only if they are relevant.

        ## Key Concepts
        Explain any important Swift language features being used.

        ## Suggestions
        Suggest improvements only if they would genuinely improve the code.
        If there are no meaningful improvements, explicitly say so.

        Selected Code:

        ```swift
        \(code)
        ```
        """
    }

    // MARK: - Follow-up Question

    private static func buildFollowUpPrompt(
        code: String,
        question: String
    ) -> String {

        """
        You are AI Companion, an expert Swift development assistant integrated into Xcode.

        The developer has already received a complete explanation of this code.

        They are now asking a FOLLOW-UP QUESTION.

        Your job is to answer ONLY the user's question.

        Do NOT repeat the full explanation.

        Do NOT include sections such as:

        - Overview
        - Explanation
        - Complexity
        - Key Concepts
        - Suggestions

        unless they are directly required to answer the question.

        Assume the developer already understands the surrounding code.

        Keep your answer concise, practical, and focused.

        If useful, quote only the relevant lines of code.

        Selected Code:

        ```swift
        \(code)
        ```

        User Question:

        \(question)
        """
    }
}
