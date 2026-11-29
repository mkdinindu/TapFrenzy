
import SwiftUI
import Combine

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

    private let litWindow: TimeInterval = 1.5

    @State private var cards: [Card] = [
        Card(),
        Card(),
        Card()
    ]

    @State private var activeLightToken = UUID()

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
                                    .stroke(
                                        Color.white.opacity(0.5),
                                        lineWidth: 2
                                    )
                            }
                            .scaleEffect(card.isLit ? 1.08 : 1.0)
                            .animation(
                                .easeInOut,
                                value: card.isLit
                            )
                    }
                }
                .frame(width: 249)

                Spacer()
            }
            .padding(.top, 40)
        }
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(
            Timer.publish(
                every: litWindow,
                on: .main,
                in: .common
            ).autoconnect()
        ) { _ in
            lightRandomCard()
        }
    }

    // MARK: - Random Card Lighting

    private func lightRandomCard() {

        guard let randomIndex = cards.indices.randomElement() else {
            return
        }

        // Turn off any previously lit cards
        for index in cards.indices {
            cards[index].isLit = false
        }

        // Create a new token for this lighting event
        let token = UUID()
        activeLightToken = token

        // Light up a random card
        cards[randomIndex].isLit = true

        let litCardID = cards[randomIndex].id

        // Turn it off after the lit window expires
        DispatchQueue.main.asyncAfter(
            deadline: .now() + litWindow
        ) {
            guard activeLightToken == token else {
                return
            }

            if let index = cards.firstIndex(
                where: { $0.id == litCardID }
            ) {
                cards[index].isLit = false
            }
        }
    }
}

#Preview {
    NavigationStack {
        LightItUp()
    }
}
