import SwiftUI

struct ResponseView: View {
    let response: String
    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Explanation")
                .font(.headline)

            ScrollView {

                Text(.init(response))
                .frame(
                    maxWidth: .infinity,
                    alignment: .topLeading
                )
                .lineSpacing(6)
            }
            .frame(maxWidth: .infinity,
                   minHeight: 80, maxHeight: 200
            )

        }
        .padding()

    }
}

#Preview {
    ResponseView(
        response: """
                    ## Overview

                    This function prints the string "Hello" to the console.

                    ## Complexity

                    **Time Complexity:** O(1)

                    ## Key Concepts

                    • print()

                    • String literals

                    • Console output
                    """
               
    )
}
