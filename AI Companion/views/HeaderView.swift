import SwiftUI

struct HeaderView: View {
    @ObservedObject var model: ConversationViewModel

    let showGuide: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                switch model.connection {
                case .checking:
                    ProgressView().controlSize(.small)
                    Text("Checking Ollama…")
                case .connected:
                    Label("Ollama", systemImage: "checkmark.circle.fill")
                        .labelStyle(.titleAndIcon)
                        .symbolRenderingMode(.multicolor)
                        .accessibilityLabel("Ollama connected")
                    LocalModelPicker(model: model)
                        .labelsHidden()
                        .frame(minWidth: 110, idealWidth: 156, maxWidth: 190)
                case .offline, .empty:
                    Label(model.connection == .offline ? "Ollama offline" : "No local models",
                          systemImage: "exclamationmark.triangle.fill")
                        .symbolRenderingMode(.multicolor)
                    Button("Set Up Ollama", action: showGuide)
                }
                Spacer(minLength: 2)
                Button {
                    Task { await model.refreshModels() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(model.refreshing)
                .accessibilityLabel("Refresh Ollama connection and models")
                .help("Refresh Ollama connection and models")
                HistoryControls(model: model, compact: true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            Divider()
        }
    }
}

struct LocalModelPicker: View {
    @ObservedObject var model: ConversationViewModel

    var body: some View {
        Picker("Local model", selection: Binding(get: { model.selectedModel }, set: model.chooseModel)) {
            if model.selectedModel.isEmpty { Text("Choose model").tag("") }
            ForEach(model.models, id: \.self) { Text($0).tag($0) }
        }
        .disabled(model.isLoading)
    }
}

struct HistoryControls: View {
    @ObservedObject var model: ConversationViewModel
    var compact = false
    @State private var confirming = false
    @State private var codeToClear: String?
    @State private var failure: String?

    @ViewBuilder private var actions: some View {
        Button("Clear This Conversation…") {
            codeToClear = model.selectedCode
            confirming = true
        }
        .disabled(model.selectedCode.isEmpty)
        Button("Delete All History…", role: .destructive) {
            codeToClear = nil
            confirming = true
        }
    }

    var body: some View {
        HStack {
            if compact {
                Menu { actions } label: { Image(systemName: "clock.arrow.circlepath") }
                    .fixedSize()
                    .accessibilityLabel("Manage conversation history")
                    .help("Conversation history")
            } else {
                actions
            }
        }
        .confirmationDialog(codeToClear == nil ? "Delete all history?" : "Clear this conversation?",
                            isPresented: $confirming, titleVisibility: .visible) {
            if let codeToClear {
                Button("Clear Conversation", role: .destructive) {
                    model.clearConversation(for: codeToClear)
                    reportFailure()
                }
            } else {
                Button("Delete All History", role: .destructive) { model.deleteAllHistory(); reportFailure() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(codeToClear == nil
                 ? "Stops all responses and deletes every saved conversation and the retained selection from this Mac. This cannot be undone."
                 : "Stops this response and removes all messages for this exact snippet across projects. The selection stays available.")
        }
        .onChange(of: model.selectedCode) { confirming = false; codeToClear = nil }
        .alert("Couldn’t clear history", isPresented: Binding(
            get: { failure != nil },
            set: { if !$0 { failure = nil } }
        )) { Button("OK") {} } message: { Text(failure ?? "") }
    }

    private func reportFailure() {
        failure = model.deletionError
        model.deletionError = nil
    }
}
