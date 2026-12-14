
import Foundation

class TriviaService {

    func fetchTrivia() async throws -> [Trivia] {

        let url = URL(
            string: "https://opentdb.com/api.php?amount=10&category=9&difficulty=hard"
        )!

        let (data, _) = try await URLSession.shared.data(from: url)

        let response = try JSONDecoder().decode(
            TriviaResponse.self,
            from: data
        )

        return response.results
    }
  
    /*
    func fetchTrivia() async throws -> [Trivia] {
        throw URLError(.notConnectedToInternet)
    }
     */
}
