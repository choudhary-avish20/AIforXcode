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
            
            ZStack {
                ResponseView(response: viewModel.response)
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
                Task {
                    await viewModel.generateResponse()
                }
            }
        }
        .frame(width: 580, height: 620)
    }
}

#Preview {
    MainView()
}
