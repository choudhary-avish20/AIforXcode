import SwiftUI

private enum Guide: Int, Identifiable {
    case setup, model
    var id: Int { rawValue }
}

struct MainView: View {
    
    @ObservedObject var viewModel: ConversationViewModel
    @State private var guide: Guide?
    @State private var columns = NavigationSplitViewVisibility.automatic

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            List(selection: Binding<ConversationID?>(
                get: { viewModel.activeID },
                set: { if let id = $0 { viewModel.resume(id) } }
            )) {
                ForEach(viewModel.history) { chat in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(verbatim: chat.selectedCode.trimmingCharacters(in: .whitespacesAndNewlines))
                            .font(.system(.callout, design: .monospaced))
                            .lineLimit(2)
                        Text(chat.updatedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 5)
                    .tag(chat.id)
                }
            }
            .listStyle(.sidebar)
            .overlay {
                if viewModel.history.isEmpty { Text("No saved chats").foregroundStyle(.secondary) }
            }
            .navigationTitle("History")
            .navigationSplitViewColumnWidth(min: 165, ideal: 220, max: 320)
        } detail: {
            conversation
                .frame(minWidth: 410, minHeight: 540)
        }
        .navigationSplitViewStyle(.balanced)
        .sheet(item: $guide) { step in
            SetupGuide(model: viewModel, startAtModel: step == .model) { guide = nil }
        }
    }

    private var conversation: some View {
        VStack(spacing: 0) {
            HeaderView(model: viewModel) { guide = .model }
            if !viewModel.selectedCode.isEmpty {
                CodeCard(code: viewModel.selectedCode, language: viewModel.selectedLanguage)
                    .id(viewModel.activeID)
            }
            Group {
                if viewModel.selectedCode.isEmpty {
                    ContentUnavailableView {
                        Label {
                            Text("Select Swift code in Xcode")
                        } icon: {
                            Image(nsImage: NSApp.applicationIconImage)
                                .resizable().frame(width: 76, height: 76)
                        }
                    } description: {
                        Text("Choose Editor → AIForXcodeExtension → Source Editor Command, or open a saved chat from History.")
                    } actions: {
                        Button("Show Setup Guide") { guide = .setup }
                    }
                } else if viewModel.entries.isEmpty && !viewModel.isLoading && viewModel.retryNotice == nil {
                    ContentUnavailableView("Start a conversation", systemImage: "bubble.left.and.bubble.right",
                        description: Text(viewModel.canSend ? "Choose a suggestion or ask about this snippet." : (viewModel.models.isEmpty ? viewModel.status : "Choose a local model above.")))
                } else {
                    ResponseView(entries: viewModel.entries, partial: viewModel.partial)
                        .id(viewModel.activeID)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()

            if viewModel.isLoading {
                HStack {
                    ProgressView().controlSize(.small)
                    Text(viewModel.partial.isEmpty ? "Waiting for Ollama…" : "Writing response…")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Stop", systemImage: "stop.fill") { viewModel.stop() }
                        .keyboardShortcut(".", modifiers: .command)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            } else if let notice = viewModel.retryNotice {
                HStack {
                    Text(notice)
                        .lineLimit(3)
                        .help(notice)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Retry", systemImage: "arrow.clockwise") {
                        viewModel.retry()
                    }
                    .disabled(!viewModel.canSend)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }

            if viewModel.canSend {
                HStack(spacing: 8) {
                    ForEach(ReadingAction.allCases, id: \.self) { action in
                        Button(action.rawValue) { viewModel.run(action) }
                            .help(action.suggestion)
                    }
                    Spacer()
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }

            InputBar(
                prompt: $viewModel.prompt
            ) {
                viewModel.send()
            }
            .disabled(!viewModel.canSend)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

#Preview {
    MainView(viewModel: ConversationViewModel())
}
