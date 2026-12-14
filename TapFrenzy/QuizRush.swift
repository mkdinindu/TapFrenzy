
import SwiftUI

struct QuizRush: View {

    private let arcadeFont = "PressStart2P-Regular"

    @StateObject private var viewModel = QuizViewModel()

    var body: some View {

        ZStack {

            // MARK: - Full-bleed Background

            GeometryReader { proxy in

                Image("ArcadeBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: proxy.size.width,
                        height: proxy.size.height
                    )
                    .clipped()
            }
            .ignoresSafeArea()

            Color.black.opacity(0.5)
                .ignoresSafeArea()

            // MARK: - Main Content

            ScrollView(showsIndicators: false) {

                VStack(spacing: 18) {

                    // MARK: - Heading

                    Text("QUIZ RUSH")
                        .font(.custom(arcadeFont, size: 22))
                        .foregroundColor(.yellow)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)

                    switch viewModel.viewState {

                    // MARK: - Loading

                    case .loading:

                        ProgressView("Loading questions...")
                            .tint(.yellow)
                            .foregroundColor(.white)
                            .padding(.top, 40)

                    // MARK: - Failed

                    case .failed(let error):

                        VStack(spacing: 16) {

                            Text(error)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)

                            Button("RETRY") {

                                Task {
                                    await viewModel.load()
                                }
                            }
                            .font(.custom(arcadeFont, size: 12))
                            .foregroundColor(.yellow)
                        }
                        .padding(.top, 40)

                    // MARK: - Loaded

                    case .loaded(let questions):

                        if viewModel.currentIndex < questions.count {

                            // MARK: - Score & Streak

                            HStack {

                                Text("SCORE: \(viewModel.score)")

                                Spacer()

                                Text("STREAK: \(viewModel.streak)")
                            }
                            .font(.custom(arcadeFont, size: 9))
                            .foregroundColor(.yellow)

                            Spacer(minLength: 60)

                            // MARK: - Question Progress

                            VStack(spacing: 12) {

                                Text(
                                    "QUESTION \(viewModel.currentIndex + 1) / \(questions.count)"
                                )
                                .font(.custom(arcadeFont, size: 9))
                                .foregroundColor(.white)

                                // Countdown Timer

                                Text("TIME: \(viewModel.remainingTime)")
                                    .font(.custom(arcadeFont, size: 12))
                                    .foregroundColor(
                                        viewModel.remainingTime <= 5
                                        ? .red
                                        : .yellow
                                    )
                            }

                            // MARK: - Question Box

                            Text(
                                questions[viewModel.currentIndex].displayQuestion
                            )
                            .font(.custom(arcadeFont, size: 14))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity)
                            .padding(15)
                            .background(Color.black.opacity(0.75))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.yellow, lineWidth: 2)
                            )
                            .cornerRadius(12)

                            // MARK: - Answer Buttons

                            VStack(spacing: 12) {

                                ForEach(
                                    viewModel.answerOptions,
                                    id: \.self
                                ) { answer in

                                    Button {

                                        viewModel.submitAnswer(answer)

                                    } label: {

                                        Text(answer)
                                            .font(.custom(arcadeFont, size: 9))
                                            .multilineTextAlignment(.center)
                                            .fixedSize(
                                                horizontal: false,
                                                vertical: true
                                            )
                                            .foregroundColor(
                                                answerTextColor(for: answer)
                                            )
                                            .frame(maxWidth: .infinity)
                                            .padding(14)
                                            .background(
                                                answerColor(for: answer)
                                            )
                                            .overlay(
                                                RoundedRectangle(
                                                    cornerRadius: 10
                                                )
                                                .stroke(
                                                    Color.yellow,
                                                    lineWidth: 1
                                                )
                                            )
                                            .cornerRadius(10)
                                    }
                                    .disabled(
                                        viewModel.selectedAnswer != nil
                                    )
                                }
                            }

                        } else {

                            // MARK: - Quiz Completed

                            VStack(spacing: 25) {

                                Text("QUIZ COMPLETED!")
                                    .font(.custom(arcadeFont, size: 16))
                                    .foregroundColor(.yellow)
                                    .multilineTextAlignment(.center)

                                Text("FINAL SCORE")
                                    .font(.custom(arcadeFont, size: 11))
                                    .foregroundColor(.white)

                                Text(
                                    "\(viewModel.score) / \(questions.count)"
                                )
                                .font(.custom(arcadeFont, size: 22))
                                .foregroundColor(.yellow)

                                Button {

                                    Task {
                                        await viewModel.load()
                                    }

                                } label: {

                                    Text("PLAY AGAIN")
                                        .font(.custom(arcadeFont, size: 11))
                                        .foregroundColor(.black)
                                        .padding(15)
                                        .background(Color.yellow)
                                        .cornerRadius(10)
                                }
                            }
                            .padding(.top, 24)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
        }
        .task {
            await viewModel.load()
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Answer Background Color

    private func answerColor(for answer: String) -> Color {

        guard let selected = viewModel.selectedAnswer else {

            return Color.black.opacity(0.75)
        }

        let correctAnswer = viewModel.questions[
            viewModel.currentIndex
        ].displayCorrectAnswer

        if viewModel.feedback == .correct && answer == selected {

            return .green
        }

        if viewModel.feedback == .incorrect {

            if answer == selected {
                return .red
            }

            if answer == correctAnswer {
                return .yellow
            }
        }

        return Color.black.opacity(0.75)
    }

    // MARK: - Answer Text Color

    private func answerTextColor(for answer: String) -> Color {

        if viewModel.feedback == .incorrect {

            let correctAnswer = viewModel.questions[
                viewModel.currentIndex
            ].displayCorrectAnswer

            if answer == correctAnswer {
                return .black
            }
        }

        return .white
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {
        QuizRush()
    }
}
