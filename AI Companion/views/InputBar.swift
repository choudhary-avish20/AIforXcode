import SwiftUI

extension Notification.Name {
    static let focusMessage = Notification.Name("AICompanion.focusMessage")
}

struct InputBar: View {

    @Binding var prompt: String

    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var focused: Bool
    let onSend: () -> Void

    var body: some View {

        HStack(spacing: 12) {
            TextField(
                "Ask about the selected code...",
                text: $prompt
            )
            .textFieldStyle(.plain)
            .focused($focused)
            .onReceive(NotificationCenter.default.publisher(for: .focusMessage)) { _ in
                if isEnabled { focused = true }
            }
            .onSubmit {
                onSend()
            }

            SendButton(
                isEnabled: !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                action: onSend
            )
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(nsColor: .textBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(nsColor: .separatorColor))
        )
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

struct SendButton: View {

    let isEnabled: Bool
    let action: () -> Void

    var body: some View {

        Button(action: action) {
            Image(systemName: "arrow.up")
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(
                            isEnabled
                            ? Color.accentColor
                            : Color.gray
                        )
                )
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

//#Preview {
//    @Previewable
//    @State var prompt = ""
//
//    InputBar(
//        prompt: $prompt
//    ) {
//
//    }
//}
