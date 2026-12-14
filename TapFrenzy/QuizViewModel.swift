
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

    // MARK: - Timer Properties

    @Published var remainingTime = 20
    @Published var isFastAnswer = false

    private let questionTimeLimit = 20
    private let fastAnswerLimit = 10

    private var questionStartTime: Date?
    private var timerTask: Task<Void, Never>?
    private var answerTask: Task<Void, Never>?

    private let triviaService = TriviaService()

    // MARK: - Load Questions

    func load() async {

        timerTask?.cancel()
        answerTask?.cancel()

        viewState = .loading
        questions = []
        currentIndex = 0
        score = 0
        streak = 0
        answerOptions = []
        selectedAnswer = nil
        feedback = nil
        remainingTime = questionTimeLimit
        isFastAnswer = false

        do {
            questions = try await triviaService.fetchTrivia()

            if questions.isEmpty {
                viewState = .failed("No questions received.")
            } else {
                viewState = .loaded(questions)
                prepareAnswers()
                startTimer()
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

    // MARK: - Start Timer

    private func startTimer() {

        timerTask?.cancel()

        questionStartTime = Date()
        remainingTime = questionTimeLimit

        let deadline = Date().addingTimeInterval(
            TimeInterval(questionTimeLimit)
        )

        timerTask = Task { [weak self] in

            while !Task.isCancelled {

                let timeLeft = deadline.timeIntervalSinceNow

                if timeLeft <= 0 {
                    break
                }

                self?.remainingTime = Int(ceil(timeLeft))

                do {
                    try await Task.sleep(
                        nanoseconds: 100_000_000
                    )
                } catch {
                    return
                }
            }

            guard !Task.isCancelled else {
                return
            }

            self?.remainingTime = 0
            self?.handleTimeout()
        }
    }

    // MARK: - Handle Timeout

    private func handleTimeout() {

        guard selectedAnswer == nil,
              currentIndex < questions.count else {
            return
        }

        // No points for unanswered questions.
        streak = 0

        moveToNextQuestion()
    }

    // MARK: - Submit Answer

    func submitAnswer(_ answer: String) {

        guard selectedAnswer == nil,
              currentIndex < questions.count else {
            return
        }

        timerTask?.cancel()

        selectedAnswer = answer

        let elapsedTime = Date().timeIntervalSince(
            questionStartTime ?? Date()
        )

        // Fast answer means under 10 seconds.
        isFastAnswer = elapsedTime < Double(fastAnswerLimit)

        let correctAnswer = questions[currentIndex].displayCorrectAnswer

        if answer == correctAnswer {
            score += 1

            if isFastAnswer {
                score += 1
            }

            streak += 1
            feedback = .correct
        } else {
            streak = 0
            feedback = .incorrect
        }

        // Show answer feedback for 0.8 seconds.
        answerTask?.cancel()

        answerTask = Task { [weak self] in

            do {
                try await Task.sleep(
                    nanoseconds: 800_000_000
                )
            } catch {
                return
            }

            guard !Task.isCancelled else {
                return
            }

            self?.moveToNextQuestion()
        }
    }

    // MARK: - Move to Next Question

    private func moveToNextQuestion() {

        timerTask?.cancel()

        currentIndex += 1

        selectedAnswer = nil
        feedback = nil
        isFastAnswer = false

        if currentIndex < questions.count {

            prepareAnswers()
            startTimer()

        } else {

            remainingTime = 0
        }
    }
}
