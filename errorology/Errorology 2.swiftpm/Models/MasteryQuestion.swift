import Foundation

enum MasteryQuestionType: Hashable {
    case mcq(options: [String], correctIndex: Int)
    case matching(pairs: [MatchingPair])
    case codeSnippet(codeWithBlank: String, choices: [String], correctIndex: Int)
}

struct MatchingPair: Hashable, Identifiable {
    let id = UUID()
    let term: String
    let definition: String
}

struct MasteryQuestion: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let type: MasteryQuestionType
    let explanation: String
}
