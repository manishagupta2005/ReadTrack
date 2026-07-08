import Foundation

struct MasteryData {
    static let questions: [ErrorCategory: [MasteryQuestion]] = [
        .compileTime: [
            MasteryQuestion(
                text: "Which of the following best describes the core cause of compile-time errors?",
                type: .mcq(
                    options: [
                        "The app ran out of memory.",
                        "The code violated the language's grammar or type rules.",
                        "Two threads tried to access the same variable simultaneously.",
                        "A loop never reached its termination condition."
                    ],
                    correctIndex: 1
                ),
                explanation: "Compile-time errors occur when the compiler cannot parse your code because it violates syntax or type rules."
            ),
            MasteryQuestion(
                text: "Match the Compile-Time Error to its description.",
                type: .matching(
                    pairs: [
                        MatchingPair(term: "Syntax Error", definition: "A typo or missing punctuation"),
                        MatchingPair(term: "Type Mismatch", definition: "Assigning text to a number variable"),
                        MatchingPair(term: "Undeclared Variable", definition: "Using a name before creating it")
                    ]
                ),
                explanation: "Each of these prevents the compiler from successfully building your application."
            ),
            MasteryQuestion(
                text: "Fill in the blank to fix this type mismatch error:\n\nvar score: Int = _____ \nscore = score + 10",
                type: .codeSnippet(
                    codeWithBlank: "var score: Int = _____ \nscore = score + 10",
                    choices: ["\"0\"", "0", "true", "0.0"],
                    correctIndex: 1
                ),
                explanation: "Because `score` is strictly typed as an `Int` (Integer), you must initialize it with a whole number like 0."
            )
        ],
        
        .runTime: [
            MasteryQuestion(
                text: "When does a runtime error typically strike?",
                type: .mcq(
                    options: [
                        "When you type the code.",
                        "When you press 'Build' in Xcode.",
                        "While the application is actively executing.",
                        "Only when the user downloads the app."
                    ],
                    correctIndex: 2
                ),
                explanation: "Runtime errors occur during active execution (running) when the program attempts an impossible operation."
            ),
            MasteryQuestion(
                text: "Match the Runtime Error to its common fix.",
                type: .matching(
                    pairs: [
                        MatchingPair(term: "Null Pointer", definition: "Safely unwrap Optionals before use"),
                        MatchingPair(term: "Infinite Loop", definition: "Ensure the loop has a reachable exit condition"),
                        MatchingPair(term: "Index out of bounds", definition: "Check that index is less than the array count")
                    ]
                ),
                explanation: "Anticipating runtime conditions and safeguarding against them is key to preventing crashes."
            ),
            MasteryQuestion(
                text: "Fill in the blank to intentionally cause an Index out of bounds error:\n\nlet colors = [\"Red\", \"Green\", \"Blue\"]\nlet selection = colors[_____]",
                type: .codeSnippet(
                    codeWithBlank: "let colors = [\"Red\", \"Green\", \"Blue\"]\nlet selection = colors[_____]",
                    choices: ["0", "1", "2", "3"],
                    correctIndex: 3
                ),
                explanation: "The array has 3 items, so its valid indices are 0, 1, and 2. Requesting index 3 asks for a 4th item that doesn't exist, crashing the app."
            )
        ],
        
        .logicalSystem: [
            MasteryQuestion(
                text: "Why are System Errors often harder to debug than Compile Time errors?",
                type: .mcq(
                    options: [
                        "The compiler highlights exactly where they are.",
                        "They don't always crash the app immediately, but silently degrade performance.",
                        "They only happen on older iPhones.",
                        "They are usually just typos."
                    ],
                    correctIndex: 1
                ),
                explanation: "System errors like memory leaks or race conditions can happen silently and only manifest after prolonged use or under specific timings."
            ),
            MasteryQuestion(
                text: "Match the System Concept to its behavior.",
                type: .matching(
                    pairs: [
                        MatchingPair(term: "Memory Leak", definition: "Allocated RAM that is never released back to the OS"),
                        MatchingPair(term: "Thread Deadlock", definition: "Two processes permanently waiting on each other"),
                        MatchingPair(term: "Retain Cycle", definition: "Objects holding strong references to each other")
                    ]
                ),
                explanation: "Understanding these advanced concepts is crucial for building stable, high-performance applications."
            ),
            MasteryQuestion(
                text: "Fill in the blank to identify the missing lock concept:\n\nThread A holds Lock 1 and waits for Lock 2.\nThread B holds Lock 2 and waits for Lock 1.\n\nThis creates a _____.",
                type: .codeSnippet(
                    codeWithBlank: "Thread A holds Lock 1 and waits for Lock 2.\nThread B holds Lock 2 and waits for Lock 1.\n\nThis creates a _____.",
                    choices: ["Retain Cycle", "Memory Leak", "Thread Deadlock"],
                    correctIndex: 2
                ),
                explanation: "This is the classic definition of a deadlock, where neither thread can proceed."
            )
        ]
    ]
}
