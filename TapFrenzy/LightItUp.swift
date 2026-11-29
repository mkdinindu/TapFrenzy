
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

    @State private var score = 0

    @State private var activeLightToken = UUID()
    @State private var feedbackToken = UUID()

    @State private var feedbackCardID: UUID?
    @State private var feedbackColor: Color = .clear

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

                // Score Display
                VStack(spacing: 10) {
                    Text("SCORE")
                        .font(.custom(arcadeFont, size: 12))
                        .foregroundColor(.white)

                    Text("\(score)")
                        .font(.custom(arcadeFont, size: 22))
                        .foregroundColor(.yellow)
                }

                // Card Grid
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(cards) { card in

                        Button {
                            handleTap(card)
                        } label: {

                            RoundedRectangle(cornerRadius: 12)
                                .fill(cardColor(for: card))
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
                        .buttonStyle(.plain)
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

    // MARK: - Card Colors

    private func cardColor(for card: Card) -> Color {

        if card.isLit {
            return .yellow
        }

        if feedbackCardID == card.id {
            return feedbackColor
        }

        return Color.gray.opacity(0.35)
    }

    // MARK: - Random Card Lighting

    private func lightRandomCard() {

        guard let randomIndex = cards.indices.randomElement() else {
            return
        }

        // Turn off previously lit cards
        for index in cards.indices {
            cards[index].isLit = false
        }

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
            ), cards[index].isLit {

                // Missed card: apply penalty
                score = max(0, score - 1)

                flashFeedback(
                    for: litCardID,
                    color: .red
                )

                cards[index].isLit = false
            }
        }
    }

    // MARK: - Handle Taps

    private func handleTap(_ card: Card) {

        guard let index = cards.firstIndex(
            where: { $0.id == card.id }
        ) else {
            return
        }

        if cards[index].isLit {

            // Correct tap
            score += 1

            flashFeedback(
                for: card.id,
                color: .green
            )

            // Prevent the expiry callback from penalising this tap
            activeLightToken = UUID()

            cards[index].isLit = false

        } else {

            // Wrong tap
            score = max(0, score - 1)

            flashFeedback(
                for: card.id,
                color: .red
            )
        }
    }

    // MARK: - Visual Feedback

    private func flashFeedback(
        for cardID: UUID,
        color: Color
    ) {

        let token = UUID()
        feedbackToken = token

        withAnimation(.easeInOut(duration: 0.15)) {
            feedbackCardID = cardID
            feedbackColor = color
        }

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.3
        ) {
            guard feedbackToken == token else {
                return
            }

            withAnimation(.easeInOut(duration: 0.15)) {
                feedbackCardID = nil
                feedbackColor = .clear
            }
        }
    }
}

#Preview {
    NavigationStack {
        LightItUp()
    }
}
