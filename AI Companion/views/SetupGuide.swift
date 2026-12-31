import SwiftUI

struct SetupGuide: View {
    @ObservedObject var model: ConversationViewModel
    let finish: () -> Void
    @State private var page: Int

    init(model: ConversationViewModel, startAtModel: Bool = false, finish: @escaping () -> Void) {
        self.model = model
        self.finish = finish
        _page = State(initialValue: startAtModel ? 2 : 0)
    }

    private let titles = ["Understand Swift locally", "Enable the Xcode extension", "Choose a local model"]
    private let icons = ["lock.shield", "hammer", "cpu"]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                if page == 0 {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable().frame(width: 48, height: 48)
                } else {
                    Image(systemName: icons[page])
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                }
                Spacer()
                Text("Step \(page + 1) of \(titles.count)").foregroundStyle(.secondary)
            }
            Text(titles[page]).font(.title.bold()).accessibilityAddTraits(.isHeader)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch page {
                    case 0:
                        detail("chevron.left.forwardslash.chevron.right", "Read without editing",
                               "Select Swift in Xcode to get an explanation, walk through it or review edge cases. Your source stays untouched.")
                        detail("desktopcomputer", "On this Mac",
                               "Ollama answers locally using the selection and its chat. No account is required. The companion saves selections, questions and completed replies on this Mac.")
                        detail("clock", "You control history",
                               "Identical snippets share a chat across projects. In Settings → History, clear one chat or delete everything, including the retained selection.")
                    case 1:
                        detail("1.circle", "Run AIForXcode once",
                               "Open the extension host app. If building from source, run the AIForXcode scheme on My Mac.")
                        detail("2.circle", "Turn on AIForXcodeExtension",
                               "In System Settings → General → Login Items & Extensions, find Xcode Source Editor and enable AIForXcodeExtension. Restart Xcode if the command is missing.")
                        detail("3.circle", "Send a Swift selection",
                               "Select code in a Swift file, then choose Editor → AIForXcodeExtension → Source Editor Command.")
                        if model.editorInvocation > 0 {
                            Label("Selection received from Xcode", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    default:
                        ModelSetup(model: model)
                        Divider()
                        Text("New snippets start with Explain. Use the menu bar to reopen the companion or return to Settings → General for this guide.")
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
            Divider()
            HStack {
                Button("Set Up Later", action: finish).keyboardShortcut(.cancelAction)
                Spacer()
                if page > 0 { Button("Back") { page -= 1 } }
                if page < titles.count - 1 {
                    Button("Continue") { page += 1 }.keyboardShortcut(.defaultAction)
                } else {
                    Button("Finish", action: finish)
                        .keyboardShortcut(.defaultAction)
                        .disabled(model.selectedModel.isEmpty)
                }
            }
        }
        .padding(26)
        .frame(width: 490, height: 440)
        .interactiveDismissDisabled()
    }

    private func detail(_ icon: String, _ title: String, _ description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(Color.accentColor).frame(width: 22)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(description).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
