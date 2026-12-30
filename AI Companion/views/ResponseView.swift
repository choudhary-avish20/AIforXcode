import SwiftUI

struct ResponseView: View {
    let entries: [String]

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
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: entries, initial: true) {
                    if let latest = entries.indices.last {
                        proxy.scrollTo(latest, anchor: .top)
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
