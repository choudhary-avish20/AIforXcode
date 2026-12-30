import SwiftUI

struct MainView: View {
    
    @ObservedObject var viewModel: ConversationViewModel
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
                        Text(chat.updatedAt, style: .relative)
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
    }

    private var conversation: some View {
        VStack(spacing: 0) {
            HeaderView(model: viewModel)
            if !viewModel.selectedCode.isEmpty {
                CodeCard(code: viewModel.selectedCode, language: viewModel.selectedLanguage)
                    .id(viewModel.activeID)
            }
            ZStack {
                if viewModel.selectedCode.isEmpty {
                    ContentUnavailableView("Select Swift code", systemImage: "chevron.left.forwardslash.chevron.right",
                        description: Text("Run the editor command in Xcode or open a saved chat."))
                } else {
                    ResponseView(entries: viewModel.entries, partial: viewModel.partial)
                        .id(viewModel.activeID)
                }
                
                if viewModel.isLoading && viewModel.partial.isEmpty {
                    ProgressView("Analyzing...")
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(nsColor: .windowBackgroundColor).opacity(0.9)))
                }
            }
            
            Divider()
            
            if viewModel.isLoading {
                Button("Stop", systemImage: "stop.fill") {
                    viewModel.stop()
                }
                .keyboardShortcut(".", modifiers: .command)
                .padding(.top, 10)
            } else if let notice = viewModel.retryNotice {
                HStack {
                    Text(notice)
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

    }
}

#Preview {
    MainView(viewModel: ConversationViewModel())
}
