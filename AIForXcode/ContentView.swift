import SwiftUI
import AppKit

struct ContentView: View {
    @State private var launchError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable().frame(width: 76, height: 76)
                VStack(alignment: .leading, spacing: 4) {
                    Text("AI for Xcode").font(.largeTitle.bold())
                    Text("Source editor extension").foregroundStyle(.secondary)
                }
            }
            Divider()
            step("1.circle", "Enable the extension",
                 "In System Settings → General → Login Items & Extensions, find Xcode Source Editor and enable AIForXcodeExtension.")
            step("2.circle", "Open AI Companion",
                 "Choose a local Ollama model in the setup guide. You can close this window once the extension is enabled.")
            step("3.circle", "Select Swift code in Xcode",
                 "Choose Editor → AIForXcodeExtension → Source Editor Command. Restart Xcode if the command is missing.")
            if let launchError {
                Label(launchError, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
            }
            HStack {
                Spacer()
                Button("Open AI Companion", action: launch)
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
            }
        }
        .padding(28)
        .frame(width: 470)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func step(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title3).foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(detail).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func launch() {
        let id = "com.avishC.AI-Companion"
        guard let url = NSRunningApplication.runningApplications(withBundleIdentifier: id).first?.bundleURL
                ?? NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else {
            launchError = "Install AI Companion or run the AI Companion scheme in Xcode once."
            return
        }
        launchError = nil
        NSWorkspace.shared.openApplication(at: url, configuration: .init()) { _, error in
            if let error {
                Task { @MainActor in launchError = error.localizedDescription }
            }
        }
    }
}
