import SwiftUI
import AppKit

@main
struct AI_CompanionApp: App {
    @NSApplicationDelegateAdaptor(CompanionDelegate.self) private var delegate
    @Environment(\.openSettings) private var openSettings
    @StateObject private var model = ConversationViewModel()
    @Environment(\.openWindow) private var openWindow
    @AppStorage("keepOnTop") private var keepOnTop = true

    var body: some Scene {
        Window("AI Companion", id: "companion") {
            MainView(viewModel: model)
                .onAppear {
                    // Keep this action available after SwiftUI releases the window.
                    delegate.onToggle = { [openWindow] in Self.toggleCompanion(openWindow) }
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Toggle(isOn: $keepOnTop) {
                            Label("Keep on Top", systemImage: keepOnTop ? "pin.fill" : "pin")
                        }
                        .toggleStyle(.button)
                        .help(keepOnTop ? "Stop floating above other windows" : "Keep above other windows")
                    }
                }
        }
        .defaultSize(width: 820, height: 700)
        .windowLevel(keepOnTop ? .floating : .normal)
        .commands {
            SidebarCommands()
            CompanionCommands(keepOnTop: $keepOnTop)
        }
        .onChange(of: model.editorInvocation) { Self.showCompanion(openWindow) }

        MenuBarExtra("AI Companion", systemImage: "chevron.left.forwardslash.chevron.right") {
            Text("Ollama · " + model.status)
            if !model.selectedModel.isEmpty { Text(model.selectedModel) }
            Divider()
            Button("Show or Hide Companion") { Self.toggleCompanion(openWindow) }
            if delegate.shortcutUnavailable {
                Text("⌃⌥Space unavailable")
            } else {
                Text("Global shortcut  ⌃⌥Space")
            }
            Toggle("Keep on Top", isOn: $keepOnTop)
            Divider()
            Button("Settings…") {
                NSApp.activate()
                openSettings()
            }
            Button("Quit AI Companion") { NSApp.terminate(nil) }
        }

        Settings {
            Form {
                Section("Window") {
                    Toggle("Keep on top", isOn: $keepOnTop)
                    LabeledContent("Show or hide companion", value: delegate.shortcutUnavailable
                                   ? "⌃⌥Space unavailable" : "⌃⌥Space")
                }
                Section("Ollama") {
                    LabeledContent("Connection", value: model.status)
                    if !model.models.isEmpty {
                        Picker("Local model", selection: Binding(get: { model.selectedModel }, set: model.chooseModel)) {
                            if model.selectedModel.isEmpty { Text("Choose model").tag("") }
                            ForEach(model.models, id: \.self) { Text($0).tag($0) }
                        }
                        .disabled(model.isLoading)
                    }
                    Button("Refresh Models") { Task { await model.refreshModels() } }
                }
            }
            .formStyle(.grouped)
            .frame(width: 440, height: 310)
        }
    }

    private static var companion: NSWindow? {
        NSApp.windows.first { $0.identifier?.rawValue == "companion" }
    }

    private static func toggleCompanion(_ openWindow: OpenWindowAction) {
        if let window = companion, window.isVisible, !window.isMiniaturized, !NSApp.isHidden {
            window.orderOut(nil)
        } else {
            Self.showCompanion(openWindow)
        }
    }

    private static func showCompanion(_ openWindow: OpenWindowAction) {
        openWindow(id: "companion")
        NSApp.unhide(nil)
        NSApp.activate()
        if let window = companion {
            if window.isMiniaturized { window.deminiaturize(nil) }
            window.makeKeyAndOrderFront(nil)
        }
    }
}

private struct CompanionCommands: Commands {
    @Binding var keepOnTop: Bool

    var body: some Commands {
        CommandGroup(after: .sidebar) {
            Toggle("Keep on Top", isOn: $keepOnTop)
                .keyboardShortcut("f", modifiers: [.command, .shift])
            Button("Focus Message Field") {
                NotificationCenter.default.post(name: .focusMessage, object: nil)
            }
            .keyboardShortcut("l")
        }
    }
}
