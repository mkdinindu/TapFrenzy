
import SwiftUI
import Combine

@MainActor
class QuizViewModel: ObservableObject {

    // MARK: - View State

    enum ViewState {
        case loading
        case loaded([Trivia])
        case failed(String)
    }

    // MARK: - Answer Feedback

    enum Feedback: Equatable {
        case correct
        case incorrect
    }

    // MARK: - Quiz Properties

    @Published var questions: [Trivia] = []

    @Published var currentIndex = 0

    @Published var score = 0

    @Published var streak = 0

    @Published var viewState: ViewState = .loading

    @Published var answerOptions: [String] = []

    @Published var selectedAnswer: String?

    @Published var feedback: Feedback?

    private let triviaService = TriviaService()

    // MARK: - Load Questions

    func load() async {

        viewState = .loading

        questions = []
        currentIndex = 0
        score = 0
        streak = 0

        answerOptions = []
        selectedAnswer = nil
        feedback = nil

        do {

            questions = try await triviaService.fetchTrivia()

            if questions.isEmpty {

                viewState = .failed("No questions received.")

            } else {

                prepareAnswers()

                viewState = .loaded(questions)
            }

        } catch {

            viewState = .failed(error.localizedDescription)
        }
    }

    // MARK: - Prepare Answers

    private func prepareAnswers() {

        guard currentIndex < questions.count else {
            return
        }

        let question = questions[currentIndex]

        answerOptions = (
            question.displayIncorrectAnswers +
            [question.displayCorrectAnswer]
        ).shuffled()
    }

    // MARK: - Submit Answer

    func submitAnswer(_ answer: String) {

        guard selectedAnswer == nil,
              currentIndex < questions.count else {
            return
        }

        selectedAnswer = answer

        let correctAnswer = questions[currentIndex].displayCorrectAnswer

        if answer == correctAnswer {

            score += 1
            streak += 1
            feedback = .correct

        } else {

            streak = 0
            feedback = .incorrect
        }

        // Wait before displaying the next question.
        Task {

            try? await Task.sleep(
                nanoseconds: 800_000_000
            )

            currentIndex += 1

            selectedAnswer = nil
            feedback = nil

            if currentIndex < questions.count {

                prepareAnswers()
            }
        }
    }
}
