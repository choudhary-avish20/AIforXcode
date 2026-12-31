import SwiftUI

struct CodeCard: View {
    let code: String
    let language: String
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Button {
                    expanded.toggle()
                } label: {
                    HStack {
                        Label(language, systemImage: "chevron.left.forwardslash.chevron.right")
                            .font(.headline)
                        Spacer()
                        Text(expanded ? "Show less" : "Show full snippet")
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                CopyCodeButton(source: code)
            }
            ScrollView([.horizontal, .vertical]) {
                Text(SwiftHighlight.render(code))
                    .font(.system(.body, design: .monospaced))
                    .fixedSize()
                    .textSelection(.enabled)
            }
            .frame(height: expanded ? 160 : 52)
        }
        .padding(12)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}
