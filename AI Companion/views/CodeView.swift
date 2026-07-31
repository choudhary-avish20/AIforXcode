import SwiftUI

import SwiftUI

struct CodeCard: View {

    let code: String
    let language: String

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            // Header
            HStack {

                Text("Selected Code")
                    .font(.headline)

                Spacer()

                Text(language)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(5)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(nsColor:.gridColor)))
            }

            // Code Container
            Text(code)
                .font(.system(.body, design: .monospaced))
                .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(nsColor: .textBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(nsColor: .separatorColor))
                )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
}



#Preview {
    CodeCard(
        code: """
        func greet() {
            print("Hello")
        }
        """,
        language: "Swift"
    )
}
