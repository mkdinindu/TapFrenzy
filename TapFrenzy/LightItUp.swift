
import SwiftUI
import Combine

// MARK: - Card Model

struct Card: Identifiable {
    let id = UUID()
    var isLit = false
}

// MARK: - Level Model

enum Level {
    case L1
    case L2
    case L3
    case L4

    var litWindow: TimeInterval {
        switch self {
        case .L1: return 1.5
        case .L2: return 1.2
        case .L3: return 1.0
        case .L4: return 0.8
        }
    }
}

// MARK: - Light It Up

struct LightItUp: View {

    private let arcadeFont = "PressStart2P-Regular"

    @State private var level: Level = .L1

    @State private var cards: [Card] = [
        Card(), Card()
    ]

    @State private var gridRows = 1
    @State private var gridColumnCount = 2

    @State private var score = 0
    @State private var elapsedTime: TimeInterval = 0

    @State private var roundStartDate: Date?
    @State private var nextLightDate = Date()
    @State private var litUntil: Date?

    @State private var gameStarted = false
    @State private var isRoundOver = false

    @State private var feedbackToken = UUID()
    @State private var feedbackCardID: UUID?
    @State private var feedbackColor: Color = .clear
    
    @State private var lives = 3
    
    
    @AppStorage("roundLength") private var roundLength = 60

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 12),
            count: gridColumnCount
        )
    }

    var body: some View {

        ZStack {
            Image("ArcadeBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 25) {

                Text("LIGHT IT UP")
                    .font(.custom(arcadeFont, size: 20))
                    .foregroundColor(.yellow)

                Text("LEVEL \(levelNumber)")
                    .font(.custom(arcadeFont, size: 14))
                    .foregroundColor(.green)

                Text("TIME: \(max(0, roundLength - Int(elapsedTime)))")
                    .font(.custom(arcadeFont, size: 12))
                    .foregroundColor(.white)

                VStack(spacing: 10) {
                    Text("SCORE")
                        .font(.custom(arcadeFont, size: 12))
                        .foregroundColor(.white)

                    Text("\(score)")
                        .font(.custom(arcadeFont, size: 22))
                        .foregroundColor(.yellow)
                }
                VStack(spacing: 10) {
                    Text("LIVES")
                        .font(.custom(arcadeFont, size: 12))
                        .foregroundColor(.white)

                    HStack(spacing: 12) {
                        ForEach(0..<3) { index in
                            Image(systemName: "heart.fill")
                                .foregroundColor(
                                    index < lives ? .red : .gray
                                )
                                .font(.system(size: 22))
                        }
                    }
                }

                // Card Grid
                LazyVGrid(columns: columns, spacing: 12) {

                    ForEach(cards) { card in

                        Button {
                            handleTap(card)
                        } label: {

                            RoundedRectangle(cornerRadius: 12)
                                .fill(cardColor(for: card))
                                .frame(width: 82, height: 82)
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
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                        .disabled(!gameStarted)
                    }
                }
                .frame(width: 249)
                
                VStack(spacing: 12) {
                    Text("ROUND LENGTH")
                        .font(.custom("PressStart2P-Regular", size: 10))
                        .foregroundColor(.yellow)

                    Picker("Round Length", selection: $roundLength) {
                        Text("30s").tag(30)
                        Text("60s").tag(60)
                        Text("90s").tag(90)
                    }
                    .pickerStyle(.segmented)
                    .disabled(gameStarted)
                    .background(Color.white.opacity(0.7))
                    .clipShape(Capsule())
                    
                }
                .padding(.horizontal, 150)

                // Start / Play Again Button
                if !gameStarted {

                    Button {
                        startGame()
                    } label: {

                        Text(
                            isRoundOver
                            ? "PLAY AGAIN"
                            : "START GAME"
                        )
                        .font(.custom(arcadeFont, size: 12))
                        .foregroundColor(.black)
                        .padding(.horizontal, 25)
                        .padding(.vertical, 18)
                        .background(Color.yellow)
                        .cornerRadius(8)
                    }
                }

                if isRoundOver {
                    Text("GAME OVER")
                        .font(.custom(arcadeFont, size: 16))
                        .foregroundColor(.red)

                    Text("FINAL SCORE: \(score)")
                        .font(.custom(arcadeFont, size: 10))
                        .foregroundColor(.white)
                }

                Spacer()
            }
            .padding(.top, 40)
        }
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(
            Timer.publish(
                every: 0.1,
                on: .main,
                in: .common
            ).autoconnect()
        ) { _ in
            updateGame()
        }
        .onAppear {
            AudioManager.shared.preload([
                "tap",
                "danger",
                "gameEnd"
            ])
        }
    }

    // MARK: - Level Information

    private var levelNumber: Int {
        switch level {
        case .L1: return 1
        case .L2: return 2
        case .L3: return 3
        case .L4: return 4
        }
    }

    private func levelForTime(_ time: TimeInterval) -> Level {

        switch time {
        case 0..<15:
            return .L1
        case 15..<30:
            return .L2
        case 30..<45:
            return .L3
        default:
            return .L4
        }
    }

    // MARK: - Start Game

    private func startGame() {

        score = 0
        elapsedTime = 0
        lives = 3

        level = .L1

        isRoundOver = false
        gameStarted = true

        litUntil = nil

        chooseRandomGrid()

        let now = Date()

        roundStartDate = now
        nextLightDate = now
    }

    // MARK: - Random Grid

    private func chooseRandomGrid() {
        if level == .L1 {
            gridRows = 1
            gridColumnCount = 3
        } else {
            gridRows = Int.random(in: 1...4)
            gridColumnCount = Int.random(in: 1...3)

            while gridRows * gridColumnCount < 2 {
                gridRows = Int.random(in: 1...5)
                gridColumnCount = Int.random(in: 1...3)
            }
        }

        cards = (0..<(gridRows * gridColumnCount)).map { _ in
            Card()
        }
    }

    // MARK: - Game Updates


    private func updateGame() {

        guard gameStarted,
              let startDate = roundStartDate else {
            return
        }

        let now = Date()

        elapsedTime = now.timeIntervalSince(startDate)

        // End round when selected duration is reached
        if elapsedTime >= Double(roundLength) {
            endRound()
            return
        }

        // Level progression
        let levelDuration = Double(roundLength) / 4.0

        let newLevel: Level

        if elapsedTime >= levelDuration * 3 {
            newLevel = .L4
        } else if elapsedTime >= levelDuration * 2 {
            newLevel = .L3
        } else if elapsedTime >= levelDuration {
            newLevel = .L2
        } else {
            newLevel = .L1
        }

        if level != newLevel {
            changeLevel(to: newLevel)
        }

        // Check whether the currently lit card has expired
        if let expiry = litUntil, now >= expiry {
            missLitCard()

            // Stop immediately if the player has lost all lives
            guard gameStarted else {
                return
            }
        }

        // Light another random card when ready
        if litUntil == nil && now >= nextLightDate {
            lightRandomCard()
        }
    }


    // MARK: - Change Level

    private func changeLevel(to newLevel: Level) {

        level = newLevel

        litUntil = nil

        chooseRandomGrid()

        nextLightDate = Date()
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

    // MARK: - Light Random Card

    private func lightRandomCard() {

        guard let randomIndex = cards.indices.randomElement() else {
            return
        }

        cards[randomIndex].isLit = true

        litUntil = Date().addingTimeInterval(level.litWindow)
    }

    // MARK: - Missed Card

    private func missLitCard() {

        guard let index = cards.firstIndex(
            where: { $0.isLit }
        ) else {
            litUntil = nil
            return
        }

        let cardID = cards[index].id

        //score = max(0, score - 1)
        lives -= 1
        flashFeedback(
            for: cardID,
            color: .red
        )

        cards[index].isLit = false
        litUntil = nil
        
        if lives <= 0 {
            endRound()
            return
        }
        nextLightDate = Date().addingTimeInterval(0.25)
        
    }

    // MARK: - Handle Taps

    private func handleTap(_ card: Card) {

        guard gameStarted,
              let index = cards.firstIndex(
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

            cards[index].isLit = false
            litUntil = nil

            nextLightDate = Date().addingTimeInterval(0.25)
            AudioManager.shared.play("tap")

        } else {

            // Wrong tap
            //score = max(0, score - 1)
            lives -= 1
            flashFeedback(
                for: card.id,
                color: .red
            )
            
            if lives <= 0 {
                    endRound()
            }
            AudioManager.shared.play("danger")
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

    // MARK: - End Round

    private func endRound() {

        gameStarted = false
        isRoundOver = true

        roundStartDate = nil
        litUntil = nil

        for index in cards.indices {
            cards[index].isLit = false
        }
        AudioManager.shared.play("gameEnd")
    }
}

#Preview {
    NavigationStack {
        LightItUp()
    }
}
