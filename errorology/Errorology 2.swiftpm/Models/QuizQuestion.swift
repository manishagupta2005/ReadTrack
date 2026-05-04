import Foundation

struct QuizQuestion: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let options: [String]
    let correctAnswerIndex: Int
    let explanation: String
}
