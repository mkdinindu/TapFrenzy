
import SwiftUI

struct LightItUp: View {

    private let arcadeFont = "PressStart2P-Regular"

    var body: some View {
        ZStack {
            Image("ArcadeBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack {
                Text("LIGHT IT UP")
                    .font(.custom(arcadeFont, size: 20))
                    .foregroundColor(.yellow)

                Spacer()
            }
            .padding(.top, 40)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    LightItUp()
}
