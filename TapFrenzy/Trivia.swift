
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

    // MARK: - Decoded Text

    var displayQuestion: String {
        question.htmlDecoded
    }

    var displayCorrectAnswer: String {
        correct_answer.htmlDecoded
    }

    var displayIncorrectAnswers: [String] {
        incorrect_answers.map { $0.htmlDecoded }
    }
}

// MARK: - HTML Entity Decoder

extension String {

    var htmlDecoded: String {

        let entities: [String: String] = [
            "&quot;": "\"",
            "&#039;": "'",
            "&#39;": "'",
            "&#x27;": "'",
            "&apos;": "'",
            "&lt;": "<",
            "&gt;": ">",
            "&ldquo;": "“",
            "&rdquo;": "”",
            "&rsquo;": "’",
            "&lsquo;": "‘",
            "&eacute;": "é",
            "&ouml;": "ö",
            "&uuml;": "ü",
            "&ntilde;": "ñ",
            "&nbsp;": " "
        ]

        var result = self

        for (entity, character) in entities {
            result = result.replacingOccurrences(
                of: entity,
                with: character
            )
        }

        // Decode ampersand last to avoid accidental double decoding.
        result = result.replacingOccurrences(
            of: "&amp;",
            with: "&"
        )

        return result
    }
}
