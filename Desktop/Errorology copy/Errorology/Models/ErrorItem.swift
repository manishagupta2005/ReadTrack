import Foundation

struct ErrorItem: Identifiable, Hashable {
    let id: String
    let title: String
    let category: ErrorCategory
    let subheadline: String
    let definition: String
    let commonCauses: [String]
    let fixTips: [String]
    let animationType: AnimationType
    let quizQuestions: [QuizQuestion]
    
    init(
        id: String = UUID().uuidString,
        title: String,
        category: ErrorCategory,
        subheadline: String,
        definition: String,
        commonCauses: [String],
        fixTips: [String],
        animationType: AnimationType,
        quizQuestions: [QuizQuestion] = []
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.subheadline = subheadline
        self.definition = definition
        self.commonCauses = commonCauses
        self.fixTips = fixTips
        self.animationType = animationType
        self.quizQuestions = quizQuestions
    }
}
