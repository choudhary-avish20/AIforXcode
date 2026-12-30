import SwiftUI

struct MainView: View {
    
    @ObservedObject var viewModel: ConversationViewModel
    var body: some View {
        VStack(spacing: 0) {
            HeaderView(model: viewModel)
            
            CodeCard(
                code: viewModel.selectedCode.isEmpty ? "// Select code in Xcode to analyze" : viewModel.selectedCode,
                language: viewModel.selectedLanguage
            )
            .frame(maxWidth: .infinity)
            .fixedSize(horizontal: false, vertical: true)
            
            Divider()
            
            HStack {
                ForEach(ReadingAction.allCases, id: \.self) { action in
                    Button(action.rawValue) {
                        viewModel.run(action)
                    }
                }
            }
            .disabled(!viewModel.canSend)
            .padding(.top, 12)

            ZStack {
                ResponseView(entries: viewModel.entries, partial: viewModel.partial)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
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

            InputBar(
                prompt: $viewModel.prompt
            ) {
                viewModel.send()
            }
            .disabled(!viewModel.canSend)
        }
        .frame(width: 580, height: 620)
    }
}

#Preview {
    MainView(viewModel: ConversationViewModel())
}
