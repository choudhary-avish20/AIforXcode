import SwiftUI

struct HeaderView: View {
    @ObservedObject var model: ConversationViewModel

    @State private var confirming = false
    @State private var codeToClear: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                ViewThatFits { Text("AI Companion").fixedSize(); EmptyView() }
                Spacer()
                Circle()
                    .fill(model.models.isEmpty ? Color.orange : .green)
                    .frame(width: 8, height: 8)
                Text(model.status)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if !model.models.isEmpty {
                    Picker("Local model", selection: Binding(
                        get: { model.selectedModel },
                        set: model.chooseModel
                    )) {
                        if model.selectedModel.isEmpty {
                            Text("Choose model").tag("")
                        }
                        ForEach(model.models, id: \.self) { Text($0).tag($0) }
                    }
                    .labelsHidden()
                    .frame(minWidth: 110, idealWidth: 150, maxWidth: 180)
                    .disabled(model.isLoading)
                }
                Button {
                    Task { await model.refreshModels() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .help("Refresh Ollama connection and models")
                Menu {
                    Button("Clear This Conversation…") {
                        codeToClear = model.selectedCode
                        confirming = true
                    }
                    .disabled(model.selectedCode.isEmpty)
                    Button("Delete All History…", role: .destructive) {
                        codeToClear = nil
                        confirming = true
                    }
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                }
                .fixedSize()
                .help("Conversation history")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Divider()
        }
        .confirmationDialog(codeToClear == nil ? "Delete all history?" : "Clear this conversation?",
                            isPresented: $confirming, titleVisibility: .visible) {
            if let codeToClear {
                Button("Clear Conversation", role: .destructive) {
                    model.clearConversation(for: codeToClear)
                }
            } else {
                Button("Delete All History", role: .destructive) { model.deleteAllHistory() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(codeToClear == nil
                 ? "Stops all responses and deletes every saved conversation and the retained selection from this Mac. This cannot be undone."
                 : "Stops this response and removes all messages for this exact snippet across projects. The selection stays available.")
        }
        .onChange(of: model.selectedCode) { confirming = false; codeToClear = nil }
        .alert("Couldn’t clear history", isPresented: Binding(
            get: { model.deletionError != nil },
            set: { if !$0 { model.deletionError = nil } }
        )) { Button("OK") {} } message: { Text(model.deletionError ?? "") }
        .task {
            while !Task.isCancelled {
                await model.refreshModels()
                try? await Task.sleep(for: .seconds(15))
            }
        }
    }
}
