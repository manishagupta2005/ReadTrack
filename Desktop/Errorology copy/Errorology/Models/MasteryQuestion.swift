import Foundation

// MARK: - Question Types

enum MasteryQuestionType: Hashable, Codable, Sendable {
    case mcq(options: [String], correctIndex: Int)
    case matching(pairs: [MatchingPair])
    case codeSnippet(codeWithBlank: String, choices: [String], correctIndex: Int)

    private enum CodingKeys: String, CodingKey { case mcq, matching, codeSnippet }

    // Custom Codable to support enum with associated values
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let value = try container.decodeIfPresent(MCQPayload.self, forKey: .mcq) {
            self = .mcq(options: value.options, correctIndex: value.correctIndex)
            return
        }
        if let value = try container.decodeIfPresent(MatchingPayload.self, forKey: .matching) {
            self = .matching(pairs: value.pairs)
            return
        }
        if let value = try container.decodeIfPresent(CodeSnippetPayload.self, forKey: .codeSnippet) {
            self = .codeSnippet(codeWithBlank: value.codeWithBlank, choices: value.choices, correctIndex: value.correctIndex)
            return
        }
        throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown MasteryQuestionType"))
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .mcq(options, correctIndex):
            try container.encode(MCQPayload(options: options, correctIndex: correctIndex), forKey: .mcq)
        case let .matching(pairs):
            try container.encode(MatchingPayload(pairs: pairs), forKey: .matching)
        case let .codeSnippet(codeWithBlank, choices, correctIndex):
            try container.encode(CodeSnippetPayload(codeWithBlank: codeWithBlank, choices: choices, correctIndex: correctIndex), forKey: .codeSnippet)
        }
    }

    private struct MCQPayload: Codable, Sendable, Hashable {
        let options: [String]
        let correctIndex: Int
    }

    private struct MatchingPayload: Codable, Sendable, Hashable {
        let pairs: [MatchingPair]
    }

    private struct CodeSnippetPayload: Codable, Sendable, Hashable {
        let codeWithBlank: String
        let choices: [String]
        let correctIndex: Int
    }
}

// MARK: - Models

struct MatchingPair: Hashable, Identifiable, Codable, Sendable {
    let id: UUID
    let term: String
    let definition: String

    init(id: UUID = UUID(), term: String, definition: String) {
        self.id = id
        self.term = term
        self.definition = definition
    }
}

struct MasteryQuestion: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let text: String
    let type: MasteryQuestionType
    let explanation: String

    init(id: UUID = UUID(), text: String, type: MasteryQuestionType, explanation: String) {
        self.id = id
        self.text = text
        self.type = type
        self.explanation = explanation
    }
}
