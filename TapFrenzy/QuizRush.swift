
import SwiftUI
import Foundation

struct QuizRush: View {

    private let arcadeFont = "PressStart2P-Regular"

    @StateObject private var viewModel = QuizViewModel()

    var body: some View {

        ZStack {

            Image("ArcadeBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 25) {

                // Game Title

                Text("QUIZ RUSH")
                    .font(.custom(arcadeFont, size: 24))
                    .foregroundColor(.yellow)

                // View States

                switch viewModel.viewState {

                case .loading:

                    ProgressView("Loading questions...")
                        .tint(.yellow)
                        .foregroundColor(.white)

                    Spacer()

                case .failed(let error):

                    Text(error)
                        .foregroundColor(.white)

                    Button("RETRY") {
                        Task {
                            await viewModel.load()
                        }
                    }
                    .foregroundColor(.black)
                    .padding()
                    .background(.yellow)
                    .cornerRadius(8)

                    Spacer()

                case .loaded:

                    if viewModel.currentIndex < viewModel.questions.count {

                        // Progress

                        Text("\(viewModel.currentIndex + 1) OF \(viewModel.questions.count)")
                            .font(.custom(arcadeFont, size: 12))
                            .foregroundColor(.white)

                        // Score and Streak

                        HStack(spacing: 40) {

                            VStack {
                                Text("SCORE")
                                    .font(.custom(arcadeFont, size: 10))
                                    .foregroundColor(.white)

                                Text("\(viewModel.score)")
                                    .foregroundColor(.yellow)
                            }

                            VStack {
                                Text("STREAK")
                                    .font(.custom(arcadeFont, size: 10))
                                    .foregroundColor(.white)

                                Text("\(viewModel.streak)")
                                    .foregroundColor(.green)
                            }
                        }

                        // Question

                        Text(viewModel.questions[viewModel.currentIndex].question)
                            .font(.headline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.black.opacity(0.4))
                            .cornerRadius(12)

                        // Answer Options

                        VStack(spacing: 15) {

                            ForEach(viewModel.answerOptions, id: \.self) { answer in

                                Button {

                                    viewModel.submitAnswer(answer)

                                } label: {

                                    Text(answer)
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.center)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(answerColor(for: answer))
                                        .cornerRadius(10)
                                }
                                .buttonStyle(.plain)
                                .disabled(viewModel.selectedAnswer != nil)
                            }
                        }
                        .modifier(
                            ShakeEffect(animatableData: viewModel.shakeTrigger)
                        )

                    } else {

                        // Quiz Completed

                        Spacer()

                        Text("QUIZ COMPLETED!")
                            .font(.custom(arcadeFont, size: 16))
                            .foregroundColor(.yellow)

                        Text("FINAL SCORE")
                            .font(.custom(arcadeFont, size: 12))
                            .foregroundColor(.white)

                        Text("\(viewModel.score) / \(viewModel.questions.count)")
                            .font(.custom(arcadeFont, size: 22))
                            .foregroundColor(.green)

                        Button("PLAY AGAIN") {
                            Task {
                                await viewModel.load()
                            }
                        }
                        .foregroundColor(.black)
                        .padding()
                        .background(.yellow)
                        .cornerRadius(8)

                        Spacer()
                    }
                }

                Spacer()

            }
            .padding(.horizontal, 25)
            .padding(.top, 40)
        }
        .task {
            await viewModel.load()
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Answer Colors

    private func answerColor(for answer: String) -> Color {

        if viewModel.selectedAnswer == answer {

            switch viewModel.feedback {

            case .correct:
                return .green

            case .incorrect:
                return .red

            case nil:
                break
            }
        }

        return Color.gray.opacity(0.4)
    }
}

// MARK: - Shake Animation

struct ShakeEffect: GeometryEffect {

    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {

        let offset = sin(animatableData * .pi * 6) * 10

        return ProjectionTransform(
            CGAffineTransform(translationX: offset, y: 0)
        )
    }
}

#Preview {
    NavigationStack {
        QuizRush()
    }
}
