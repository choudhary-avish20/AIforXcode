import SwiftUI

struct HeaderView: View {
    @ObservedObject var model: ConversationViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("AI Companion")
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
                    .frame(width: 180)
                    .disabled(model.isLoading)
                }
                Button {
                    Task { await model.refreshModels() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .help("Refresh Ollama connection and models")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Divider()
        }
        .task {
            while !Task.isCancelled {
                await model.refreshModels()
                try? await Task.sleep(for: .seconds(15))
            }
        }
    }
}
