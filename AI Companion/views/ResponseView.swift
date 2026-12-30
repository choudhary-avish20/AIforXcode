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
                            let entry = entries[index]
                            let question = entry.hasPrefix("**You:** ")
                            MarkdownReply(markdown: entry)
                                .equatable()
                                .padding(question ? 10 : 0)
                                .background(question ? Color.accentColor.opacity(0.12) : .clear,
                                            in: RoundedRectangle(cornerRadius: 10))
                                .frame(maxWidth: .infinity, alignment: question ? .trailing : .leading)
                                .lineSpacing(6)
                                .textSelection(.enabled)
                                .id(index)
                        }
                        if !partial.isEmpty {
                            MarkdownReply(markdown: partial)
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
