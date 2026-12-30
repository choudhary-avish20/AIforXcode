import SwiftUI

struct ResponseView: View {
    let entries: [String]

    var partial = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Conversation")
                .font(.headline)

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(entries.indices, id: \.self) { index in
                            Text(.init(entries[index]))
                                .lineSpacing(6)
                                .textSelection(.enabled)
                                .id(index)
                        }
                        if !partial.isEmpty {
                            Text(.init(partial))
                                .lineSpacing(6)
                            Color.clear.frame(height: 1).id("streamEnd")
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: partial, initial: true) {
                    if !partial.isEmpty { proxy.scrollTo("streamEnd", anchor: .bottom) }
                }
                .onChange(of: entries, initial: true) { _, _ in
                    guard partial.isEmpty else { return }
                    if let latest = entries.indices.last {
                        proxy.scrollTo(latest, anchor: .bottom)
                    }
                }
            }
        }
        .padding()
    }
}

#Preview {
    ResponseView(entries: ["**Explain**\n\nThis function prints a greeting."])
}
