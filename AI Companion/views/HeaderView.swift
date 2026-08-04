import SwiftUI

struct HeaderView: View {

    var body: some View {

        VStack(spacing: 0) {

            HStack {

                Text("AI Companion")

                Spacer()

                HStack(spacing: 8) {

                    Circle()
                        .fill(.green)
                        .frame(width: 8, height: 8)

                    Text(AIConfiguration.model.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            Divider()
        }
    }
}

#Preview {
    HeaderView()
}
