import SwiftUI

@main
struct AI_CompanionApp: App {
    
    @StateObject private var model = ConversationViewModel()

    var body: some Scene {
        WindowGroup {
            MainView(viewModel: model)
        }
    }
}
