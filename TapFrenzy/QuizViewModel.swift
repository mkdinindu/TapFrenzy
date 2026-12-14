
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

    enum Feedback {
        case correct
        case incorrect
    }

    // MARK: - Properties

    @Published var questions: [Trivia] = []
    @Published var currentIndex = 0
    @Published var score = 0
    @Published var streak = 0

    @Published var viewState: ViewState = .loading
    @Published var answerOptions: [String] = []

    @Published var selectedAnswer: String?
    @Published var feedback: Feedback?
    @Published var shakeTrigger: CGFloat = 0

    private let triviaService = TriviaService()

    // MARK: - Load Questions

    func load() async {

        viewState = .loading

        questions = []
        currentIndex = 0
        score = 0
        streak = 0
        feedback = nil
        selectedAnswer = nil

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

        let question = questions[currentIndex]

        answerOptions = (
            question.incorrect_answers + [question.correct_answer]
        ).shuffled()
    }

    // MARK: - Submit Answer

    func submitAnswer(_ answer: String) {

        guard selectedAnswer == nil,
              currentIndex < questions.count else {
            return
        }

        selectedAnswer = answer

        let correctAnswer = questions[currentIndex].correct_answer

        if answer == correctAnswer {

            score += 1
            streak += 1
            feedback = .correct

        } else {

            streak = 0
            feedback = .incorrect
            shakeTrigger += 1
        }

        // Delay before next question

        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)

            currentIndex += 1

            selectedAnswer = nil
            feedback = nil

            if currentIndex < questions.count {
                prepareAnswers()
            }
        }
    }
}
