
import SwiftUI

// MARK: - Card Model

struct Card: Identifiable {
    let id = UUID()
    var isLit = false
}

// MARK: - Light It Up

struct LightItUp: View {

    private let arcadeFont = "PressStart2P-Regular"

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 3
    )

    @State private var cards: [Card] = [
        Card(),
        Card(),
        Card()
    ]

    var body: some View {
        ZStack {
            Image("ArcadeBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 35) {

                Text("LIGHT IT UP")
                    .font(.custom(arcadeFont, size: 20))
                    .foregroundColor(.yellow)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(cards) { card in
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                card.isLit
                                ? Color.yellow
                                : Color.gray.opacity(0.35)
                            )
                            .frame(width: 75, height: 75)
                            .overlay {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.5), lineWidth: 2)
                            }
                            .scaleEffect(card.isLit ? 1.08 : 1.0)
                            .animation(.easeInOut, value: card.isLit)
                    }
                }
                .frame(width: 249)
                .padding(.horizontal, 25)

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
