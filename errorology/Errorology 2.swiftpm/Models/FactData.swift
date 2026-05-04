import Foundation

struct CodingFact: Identifiable, Hashable {
    let id: String
    let teaser: String
    let questionPrompt: String
    let codeSnippet: String?
    let options: [String]
    let correctOptionIndex: Int
    let detailedExplanation: String
}

struct FactData {
    static let allFacts: [CodingFact] = [
        CodingFact(
            id: "first-bug",
            teaser: "Did you know the first computer bug was an actual moth?",
            questionPrompt: "Why do we call software errors 'bugs'?",
            codeSnippet: nil,
            options: [
                "Programmers hated insects",
                "A moth was found stuck in a computer in 1947",
                "It stood for 'Basic Undefined Glitch'",
                "The first software was written in Bug lang"
            ],
            correctOptionIndex: 1,
            detailedExplanation: "In 1947, engineers working on the Harvard Mark II computer found a literal moth stuck in a relay, causing the system to fail. Grace Hopper taped the moth into the logbook and noted it as the 'first actual case of bug being found'. The term 'debugging' has been used ever since!"
        ),
        CodingFact(
            id: "rubber-duck",
            teaser: "Sometimes talking to a rubber duck is the best way to fix a crash.",
            questionPrompt: "How can an inanimate object help you write better code?",
            codeSnippet: nil,
            options: [
                "Ducks conduct electricity to fix circuits",
                "Explaining code out loud forces you to notice logical errors",
                "It's a superstition from the 1980s",
                "Squeezing a rubber duck reduces hand cramps"
            ],
            correctOptionIndex: 1,
            detailedExplanation: "This is known as 'Rubber Duck Debugging'! By forcing yourself to explain your code out loud, line-by-line, you often notice the logic error you skipped when reading it in your head. Try it next time you're stuck!"
        ),
        CodingFact(
            id: "semicolon-history",
            teaser: "A single missing semicolon can crash million-dollar rockets.",
            questionPrompt: "Why are some programming languages so strict about tiny symbols?",
            codeSnippet: """
int velocity = 1000
printf("Launch Sequence Initiated");
""",
            options: [
                "Compilers use them to know where instructions mathematically end",
                "To make code harder for beginners to read",
                "Because keyboards have too many unused buttons",
                "It was an accident from early C programming"
            ],
            correctOptionIndex: 0,
            detailedExplanation: "Computers are incredibly fast but completely literal. A compiler builds strict syntax trees to read code. Without a semicolon or correct bracket, the computer cannot tell where one instruction ends and the next begins, leading to catastrophic misinterpretation."
        ),
        CodingFact(
            id: "stack-overflow",
            teaser: "What happens when a computer runs out of memory for functions?",
            questionPrompt: "Why is the website 'Stack Overflow' named that way?",
            codeSnippet: """
func printHello() {
    print("Hello")
    printHello() // Infinite recursion
}

printHello()
""",
            options: [
                "It was founded by a developer named Stack",
                "It represents a stack of server hardware overheating",
                "It's a famous runtime error caused by using up the call stack",
                "It sounds cool"
            ],
            correctOptionIndex: 2,
            detailedExplanation: "A 'Stack Overflow' is a classic runtime error that occurs when a program uses more memory than the call stack has available, usually caused by an infinite recursive function. It crashes the program immediately—the perfect name for a debugging forum!"
        ),
        CodingFact(
            id: "off-by-one",
            teaser: "There are two hard problems in computer science: naming things, cache invalidation, and off-by-one errors.",
            questionPrompt: "Why do programmers always start counting at Zero?",
            codeSnippet: """
let array = [1, 2, 3, 4, 5]
for i in 0...5 { // Array length is 5
    print(array[i])
}
""",
            options: [
                "To save memory space on 8-bit computers",
                "Because zero is the fastest number to type",
                "Memory indexes represent the 'offset' distance from the start",
                "Early programmers just wanted to be different"
            ],
            correctOptionIndex: 2,
            detailedExplanation: "In computer memory, an index represents an 'offset' from the beginning of an array. The first element has an offset of 0. Forgetting this leads to the infamous 'Off-By-One' error, where a loop runs one time too many (crashing the app) or one time too few."
        )
    ]
    
    static var dailyFact: CodingFact {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = dayOfYear % allFacts.count
        return allFacts[index]
    }
}
