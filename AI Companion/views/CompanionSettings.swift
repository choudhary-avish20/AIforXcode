import SwiftUI

struct CompanionSettings: View {
    @ObservedObject var model: ConversationViewModel
    let shortcutUnavailable: Bool
    @AppStorage("keepOnTop") private var keepOnTop = true
    @State private var showGuide = false

    var body: some View {
        TabView {
            Form {
                Section("Window") {
                    Toggle("Keep companion above other windows", isOn: $keepOnTop)
                    Text("Closing the window keeps AI Companion in the menu bar. Choose Quit there to exit.")
                        .foregroundStyle(.secondary)
                }
                Section("Setup") {
                    Button("Show Setup Guide…") { showGuide = true }
                }
            }
            .tabItem { Label("General", systemImage: "gearshape") }

            Form {
                Section("Local Ollama") { ModelSetup(model: model) }
            }
            .tabItem { Label("Model", systemImage: "cpu") }

            Form {
                Section("Saved on this Mac") {
                    Text("Selections, questions and completed replies stay on this Mac. Identical Swift text shares one chat across projects.")
                    LabeledContent("Saved conversations", value: String(model.history.count))
                    if !model.selectedCode.isEmpty {
                        LabeledContent("Current snippet") {
                            Text(verbatim: model.selectedCode.trimmingCharacters(in: .whitespacesAndNewlines))
                                .font(.body.monospaced()).lineLimit(1)
                        }
                    }
                    HistoryControls(model: model)
                }
                Text("Clearing keeps the selected snippet. Deleting all history also removes the last selection sent from Xcode. Your model and window preferences stay unchanged.")
                    .foregroundStyle(.secondary)
            }
            .tabItem { Label("History", systemImage: "clock") }

            Form {
                Section("System-wide") {
                    LabeledContent("Show or hide companion", value: "⌃⌥Space")
                    if shortcutUnavailable {
                        Text("Shortcut unavailable. Use the menu bar, or free the shortcut and relaunch.")
                    }
                }
                Section("In AI Companion") {
                    LabeledContent("Toggle history", value: "⌃⌘S")
                    LabeledContent("Keep on top", value: "⇧⌘F")
                    LabeledContent("Focus message field", value: "⌘L")
                    LabeledContent("Send message", value: "Return")
                    LabeledContent("Stop response", value: "⌘.")
                    LabeledContent("Settings", value: "⌘,")
                }
            }
            .tabItem { Label("Shortcuts", systemImage: "keyboard") }
        }
        .formStyle(.grouped)
        .frame(width: 510, height: 400)
        .sheet(isPresented: $showGuide) {
            SetupGuide(model: model) { showGuide = false }
        }
    }
}

struct ModelSetup: View {
    @ObservedObject var model: ConversationViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(model.connection == .connected ? "Connected to Ollama" : model.status,
                      systemImage: model.connection == .connected ? "checkmark.circle.fill" : "network")
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button("Refresh") { Task { await model.refreshModels() } }
                    .disabled(model.refreshing)
            }
            switch model.connection {
            case .checking:
                ProgressView().controlSize(.small)
            case .offline:
                Link("Download Ollama for Mac", destination: URL(string: "https://ollama.com/download/mac")!)
                Text("Open the Ollama app or run this command in Terminal, then click Refresh.")
                command("ollama serve")
            case .empty:
                Text("Install a local text model in Terminal. When the download finishes, click Refresh.")
                command("ollama pull " + AIConfiguration.defaultModel)
            case .connected:
                LocalModelPicker(model: model)
                Text("Your choice is saved for future requests. Switching models keeps your conversations.")
                    .foregroundStyle(.secondary)
            }
        }
        .task { await model.refreshModels() }
    }

    private func command(_ text: String) -> some View {
        HStack {
            Text(verbatim: text).font(.body.monospaced()).textSelection(.enabled)
            Spacer()
            CopyCodeButton(source: text)
        }
    }
}
