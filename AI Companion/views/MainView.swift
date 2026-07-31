import SwiftUI

struct MainView: View {
    
    @StateObject
    private var viewModel = ConversationViewModel()
    var body: some View {
        VStack(spacing: 0) {
            HeaderView()
            
            CodeCard(
                code: viewModel.selectedCode,
                language: "Swift"
            )
            .frame(maxWidth: .infinity)
            .fixedSize(horizontal: false, vertical: true)
            
            Divider()
            
            ResponseView(response: viewModel.response)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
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
