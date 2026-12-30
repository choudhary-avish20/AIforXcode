import SwiftUI

struct MainView: View {
    
    @StateObject
    private var viewModel = ConversationViewModel()
    var body: some View {
        VStack(spacing: 0) {
            HeaderView()
            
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
            .disabled(viewModel.isLoading || viewModel.selectedCode.isEmpty)
            .padding(.top, 12)

            ZStack {
                ResponseView(entries: viewModel.entries)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                if viewModel.isLoading {
                    ProgressView("Analyzing...")
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(nsColor: .windowBackgroundColor).opacity(0.9)))
                }
            }
            
            Divider()
            
            InputBar(
                prompt: $viewModel.prompt
            ) {
                viewModel.send()
            }
            .disabled(viewModel.isLoading || viewModel.selectedCode.isEmpty)
        }
        .frame(width: 580, height: 620)
    }
}

#Preview {
    MainView()
}
