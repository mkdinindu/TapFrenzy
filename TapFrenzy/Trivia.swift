import Foundation

struct TriviaResponse: Codable {
    let response_code: Int
    let results: [Trivia]
}

struct Trivia: Codable, Identifiable {
    var id = UUID()

    let category: String
    let type: String
    let difficulty: String
    let question: String
    let correct_answer: String
    let incorrect_answers: [String]

    enum CodingKeys: String, CodingKey {
        case category, type, difficulty
        case question, correct_answer, incorrect_answers
    }
}
