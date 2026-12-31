import SwiftUI
import AppKit

@main
struct AI_CompanionApp: App {
    @StateObject private var model = ConversationViewModel()
    @Environment(\.openWindow) private var openWindow
    @AppStorage("keepOnTop") private var keepOnTop = true

    var body: some Scene {
        Window("AI Companion", id: "companion") {
            MainView(viewModel: model)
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
        .commands { SidebarCommands() }
        .onChange(of: model.editorInvocation) {
            openWindow(id: "companion")
            NSApp.unhide(nil)
            NSApp.activate()
            if let window = NSApp.windows.first(where: { $0.identifier?.rawValue == "companion" }) {
                if window.isMiniaturized { window.deminiaturize(nil) }
                window.makeKeyAndOrderFront(nil)
            }
        }
    }
}
