import Foundation

struct ErrorData {
    static let allErrors: [ErrorItem] = [
     
        ErrorItem(
            id: "syntax-error",
            title: "Syntax Error",
            category: .compileTime,
            subheadline: "Code grammar violations preventing compilation.",
            definition: "A Syntax Error occurs when code violates the grammar rules of the language, preventing the compiler from parsing or running it.",
            commonCauses: [
                "Missing or mismatched `{}`, `()`, or `\"\"`.",
                "Forgotten semicolon `;` or colon `:` after a statement.",
                "Typo in a keyword, e.g. `funct` instead of `func`."
            ],
            fixTips: [
                "Read the error message — it points to the exact line.",
                "Use bracket-matching in your IDE to find unclosed brackets.",
                "Fix errors one at a time; one missing bracket can fake many more."
            ],
            animationType: .syntaxError,
            quizQuestions: [
                QuizQuestion(
                    text: "What causes a Syntax Error?",
                    options: [
                        "Accessing a null variable",
                        "Missing a required semicolon or bracket",
                        "Running out of memory"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Syntax errors happen when the code violates language rules, like missing punctuation."
                ),
                QuizQuestion(
                    text: "When does a Syntax Error occur?",
                    options: [
                        "While the program is running",
                        "When the user clicks a button",
                        "Before the code is executed (Compile Time)"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Syntax errors are caught by the compiler before the program can ever run."
                ),
                QuizQuestion(
                    text: """
Which line causes a Syntax Error?
1. var age = 25
2. print(\"Hello\"
3. let name = \"Alex\"
""",
                    options: [
                        "Line 1",
                        "Line 2",
                        "Line 3"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Line 2 is missing the closing parenthesis `)` for the print function."
                ),
                QuizQuestion(
                    text: "Which of the following is an example of a Syntax Error?",
                    options: [
                        "Trying to open a file that doesn't exist",
                        "Forgetting to import a library",
                        "Typing `if x > 5 { print(\"Yes\")` without the closing `}`"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Missing a closing curly brace `}` breaks the structural grammar of the language, causing a syntax error."
                ),
                QuizQuestion(
                    text: "Who is responsible for catching Syntax Errors?",
                    options: [
                        "The user of the app",
                        "The CPU during execution",
                        "The Compiler/Interpreter"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "The Compiler (or Interpreter) parses the code first and will immediately halt and report syntax errors before the code can run."
                ),
                QuizQuestion(
                    text: """
Match the error to its cause:
\"Expected ',' separator\"
""",
                    options: [
                        "A variable was left empty",
                        "You forgot a comma between items in an array or function arguments",
                        "A string was not closed with quotes"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The compiler literally expected a comma `,` to separate multiple items but found something else."
                )
            ]
        ),
        
        ErrorItem(
            id: "type-mismatch",
            title: "Type Error",
            category: .compileTime,
            subheadline: "Operations on mismatched or incorrect data types.",
            definition: "A Type Error occurs when a value of one data type is used in a context that expects a different, incompatible type.",
            commonCauses: [
                "Assigning a `String` to an `Int` variable, e.g. `let age: Int = \"Twenty\"`.",
                "Adding an `Int` and a `String` without conversion.",
                "Passing a `Bool` into a function that expects a `String`."
            ],
            fixTips: [
                "Cmd-click a variable in Xcode to see its inferred type.",
                "Convert explicitly: `String(myInt)` or `Int(myString) ?? 0`.",
                "Let Xcode autocomplete show the expected parameter types."
            ],
            animationType: .typeMismatch,
            quizQuestions: [
                QuizQuestion(
                    text: "Which of the following would likely cause a Type Error?",
                    options: [
                        "let age: Int = \"Twenty\"",
                        "let name: String = \"John\"",
                        "var count = 0"
                    ],
                    correctAnswerIndex: 0,
                    explanation: "You cannot directly assign a String variable to an Integer without converting it first."
                ),
                QuizQuestion(
                    text: """
What will the compiler say about this code?
var score = 100
score = \"High\"
""",
                    options: [
                        "It will compile perfectly",
                        "Syntax Error: missing semicolon",
                        "Type Mismatch: Cannot assign value of type 'String' to type 'Int'"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "`score` was inferred as an Integer implicitly. You cannot reassign it to a String later."
                ),
                QuizQuestion(
                    text: "How do you securely fix a Type Mismatch when you absolutely need a String from an Integer?",
                    options: [
                        "Ignore the error",
                        "Change the variable name",
                        "Cast or convert the value, e.g. `String(myInt)`"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "You must explicitly convert the data type so the language knows exactly how to handle the transformation."
                ),
                QuizQuestion(
                    text: "Can you pass an Array of Strings to a function that requires a single String?",
                    options: [
                        "Yes, the compiler will pick the first string automatically",
                        "Yes, but it will combine them into one string",
                        "No, this causes a Type Mismatch error"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "`[String]` is a completely different data type than `String`. The compiler will reject this."
                ),
                QuizQuestion(
                    text: """
Match the error:
\"Binary operator '+' cannot be applied to operands of type 'Int' and 'String'\"
""",
                    options: [
                        "You tried to divide by zero",
                        "You tried to add a number and a word together without conversion",
                        "You missed a plus sign"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The `+` operator doesn't know how to mathematically add an Integer and a String together directly."
                ),
                QuizQuestion(
                    text: "Which of these pairs represents a valid implicit type conversion in some languages, but might still require caution?",
                    options: [
                        "Float to String",
                        "Integer to Float/Double",
                        "Boolean to Array"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Many languages let you mix Int and Float easily, but heavily restrict combining text and numbers or complex objects."
                )
            ]
        ),
        
        ErrorItem(
            id: "undeclared-variable",
            title: "Undeclared Variable",
            category: .compileTime,
            subheadline: "Trying to use a variable that doesn't exist.",
            definition: "An Undeclared Variable error occurs when a variable is referenced before being declared, or is accessed outside the scope in which it was defined.",
            commonCauses: [
                "Typo in the name — `userName` vs `username` are different.",
                "Missing `let` or `var` keyword when creating the variable.",
                "Accessing a variable outside the `{}` block where it was declared."
            ],
            fixTips: [
                "Always declare with `let` or `var` before the first use.",
                "Check capitalisation — Swift is case-sensitive.",
                "Move the declaration to a wider scope if multiple blocks need it."
            ],
            animationType: .undeclaredVariable,
            quizQuestions: [
                QuizQuestion(
                    text: "What causes an 'Undeclared Variable' error at Compile Time?",
                    options: [
                        "Printing the variable to the screen",
                        "Using a name the compiler has never seen before",
                        "Dividing the variable by zero"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "If you ask the computer to retrieve data for a name it hasn't mapped yet, it immediately fails to compile the references."
                ),
                QuizQuestion(
                    text: """
Why does this code cause an Undeclared Variable error?
func sayHi() {
    print(message)
}
""",
                    options: [
                        "The print function is broken",
                        "`message` was never created using let or var",
                        "The function has no return type"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The compiler cannot print `message` because you never declared it beforehand."
                ),
                QuizQuestion(
                    text: "If you declare `let Total = 50`, what happens if you try to `print(total)`?",
                    options: [
                        "It prints 50",
                        "It prints Null",
                        "An Undeclared Variable error occurs"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Most programming languages are Case-Sensitive. `Total` and `total` are considered two completely different variables by the compiler."
                ),
                QuizQuestion(
                    text: """
Match the error:
\"Cannot find 'userAge' in scope\"
""",
                    options: [
                        "userAge is a restricted keyword",
                        "The compiler looked everywhere in the current block but userAge doesn't exist",
                        "userAge is the wrong data type"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The compiler searched the 'scope' (the boundaries of your function or class) but couldn't find a variable definition for 'userAge'."
                ),
                QuizQuestion(
                    text: "How do you properly declare a variable in Swift to avoid an Undeclared Variable error?",
                    options: [
                        "variable name = \"John\"",
                        "let name = \"John\" or var name = \"John\"",
                        "name == \"John\""
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Swift requires the `let` (constant) or `var` (variable) keyword to officially declare a new variable value to the compiler."
                ),
                QuizQuestion(
                    text: "Which of these is NOT a common cause of an Undeclared Variable error?",
                    options: [
                        "Making a typo in the variable name",
                        "Forgetting to import the library where the variable lives",
                        "Attempting to divide by zero"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Dividing by zero is an Arithmetic Exception, not a variable declaration issue."
                ),
            ]
        ),
        
        ErrorItem(
            id: "redeclaration-variable",
            title: "Redeclaration",
            category: .compileTime,
            subheadline: "Declaring the exact same variable twice.",
            definition: "A Redeclaration error occurs when a variable or identifier is declared more than once within the same scope.",
            commonCauses: [
                "Copy-pasting code and forgetting to rename the variable.",
                "Writing `let count = 5` again when it's already declared — use `count = 5` to update.",
                "Two properties with the same name added to the same struct or class."
            ],
            fixTips: [
                "To update a value, drop the `let`/`var` — just write `score = 10`.",
                "Use descriptive names to avoid accidental collisions.",
                "Use Xcode Refactor → Rename to safely rename across all usages."
            ],
            animationType: .redeclarationVariable,
            quizQuestions: [
                QuizQuestion(
                    text: "How do you correctly fix a Redeclaration error if you just wanted to change `age` to 10?",
                    options: [
                        "let newAge = 10",
                        "age = 10",
                        "let age = 10"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Just use the variable name without the initialization keywords (var/let) to update its value instead of redeclaring it."
                ),
                QuizQuestion(
                    text: "What does it mean to 'Redeclare' a variable?",
                    options: [
                        "To use a variable again later in the code",
                        "To try to create a new variable using a name that is already taken in that scope",
                        "To change a variable from an Int to a String"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Redeclaring happens when you try to define two entities with the exact same identifier in the exact same sandbox space."
                ),
                QuizQuestion(
                    text: """
What happens when you compile this code?
var count = 0
var count = 5
""",
                    options: [
                        "count equals 0",
                        "count equals 5",
                        "Compile Error: Invalid redeclaration of 'count'"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "By using `var` twice for the same name `count`, the compiler throws an error because it doesn't know which `count` you are referring to."
                ),
                QuizQuestion(
                    text: "If you declare a variable called `username` inside an `if` block, and another variable called `username` outside the block, is it a Redeclaration Error?",
                    options: [
                        "Yes, always",
                        "No, because they are rigidly in different scopes (though it's called 'shadowing' and bad practice)",
                        "Only if they are both Strings"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Variables live inside their `{}` blocks (scope). If scopes are separate, compilers often allow duplicate names, though it causes developer confusion."
                ),
                QuizQuestion(
                    text: "Which keyword combination safely updates a value without triggering a Redeclaration?",
                    options: [
                        "Reusing `let`",
                        "Reusing `var`",
                        "Just writing the variable name entirely, e.g. `score = 50`"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Once declared with `var`, you can just reference the raw name `score` to update the value."
                ),
                QuizQuestion(
                    text: """
Match the error:
\"Invalid redeclaration of 'data'\"
""",
                    options: [
                        "You spelled 'data' wrong",
                        "You attempted to use the keyword 'var data' when 'data' was already created",
                        "The data is out of memory"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The compiler is explicitly stating you are breaking the rule by trying to create 'data' a second time."
                ),
            ]
        ),
        
        ErrorItem(
            id: "invalid-function-call",
            title: "Invalid Function Call",
            category: .compileTime,
            subheadline: "Using a function incorrectly or missing missing pieces.",
            definition: "An Invalid Function Call error occurs when a function is invoked with a mismatched argument count, incorrect types, or wrong argument labels.",
            commonCauses: [
                "Too few or too many arguments, e.g. `add(5)` when it needs `add(a:, b:)`.",
                "Wrong argument type, e.g. passing a `Bool` where a `String` is required.",
                "Wrong label, e.g. `greet(person:)` instead of `greet(name:)`."
            ],
            fixTips: [
                "Cmd-click the function to read its exact parameter list.",
                "Use Xcode autocomplete — it shows labels and expected types.",
                "Convert types before passing: `String(myInt)` or `Int(myDouble)`."
            ],
            animationType: .invalidFunctionCall,
            quizQuestions: [
               QuizQuestion(
                    text: "If `func add(a: Int, b: Int)` requires two arguments, what happens if you call `add(5)`?",
                    options: [
                        "It returns 5",
                        "It returns null",
                        "An Invalid Function Call compile error"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "The compiler recognizes the mismatch in arguments (1 vs 2) and refuses to build."
                ),
                QuizQuestion(
                    text: """
What is the error in this function call?
func greet(name: String) {}

greet(name: 123)
""",
                    options: [
                        "greet is not a valid word",
                        "You passed an Integer to a function requiring a String",
                        "The function has no body"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The signature strictly requires a `String`. Passing an `Int` is an invalid call."
                ),
                QuizQuestion(
                    text: "What does it mean if the compiler says 'Missing argument for parameter #2 in call'?",
                    options: [
                        "You forgot to write the function itself",
                        "The function expects 2 or more arguments, but you didn't provide enough",
                        "Parameter #2 is null"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "You must fulfill the exact 'contract' or 'signature' the function demands, including all required parameters."
                ),
                QuizQuestion(
                    text: "How do you identify the exact requirements of a function you want to call?",
                    options: [
                        "Guess until it works",
                        "Check the function signature definition or rely on IDE autocomplete",
                        "Run the code and wait for a runtime crash"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The signature `func name(parameters) -> ReturnType` acts as a rigid contract."
                ),
                QuizQuestion(
                    text: """
Match the error:
\"Extra argument 'limit' in call\"
""",
                    options: [
                        "You passed too many parameters into the function",
                        "The limit was reached",
                        "The integer was too big"
                    ],
                    correctAnswerIndex: 0,
                    explanation: "If a function only asks for 1 argument, passing 2 (like an extra 'limit' argument) makes the call invalid."
                ),
                QuizQuestion(
                    text: "If `func calculatePrice() -> Double` takes NO arguments, which is the valid call?",
                    options: [
                        "calculatePrice(0)",
                        "calculatePrice(price: 10)",
                        "calculatePrice()"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Even if it takes no arguments, you still must use the empty parenthesis `()` to invoke it exactly as defined."
                )
            ]
        ),
        ErrorItem(
            id: "null-pointer",
            title: "Null Pointer",
            category: .runTime,
            subheadline: "Accessing an uninitialized or null object.",
            definition: "A Null Pointer Exception occurs when a program attempts to access or dereference an object reference that holds no value (nil).",
            commonCauses: [
                "Force-unwrapping with `!` on a `nil` optional, e.g. `user!.name`.",
                "Reading a property from a network response before checking if data arrived.",
                "A delegate or reference set to `nil` elsewhere, still accessed here."
            ],
            fixTips: [
                "Use `if let` or `guard let` instead of `!` to safely unwrap.",
                "Use `??` for a default: `user?.name ?? \"Guest\"`.",
                "Check the crash log for 'unexpectedly found nil' to find the exact line."
            ],
            animationType: .nullPointer,
            quizQuestions: [
                QuizQuestion(
                    text: "How can you prevent a Null Pointer Exception?",
                    options: [
                        "Use an infinite loop",
                        "Safely unwrap or check for null before accessing",
                        "Always assign integers to strings"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Checking for null or using safe unwrapping patterns prevents the app from crashing when encountering null values."
                ),
                QuizQuestion(
                    text: "What does 'Null' or 'Nil' represent in programming?",
                    options: [
                        "The number zero (0)",
                        "An empty string (\"\")",
                        "The total absence of a value or object reference"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Null means 'nothing exists here.' It is distinct from zero or an empty string, which are actual values."
                ),
                QuizQuestion(
                    text: """
What happens at runtime if this code executes?
var user: User? = nil
print(user!.name)
""",
                    options: [
                        "It prints 'user'",
                        "It prints a blank space",
                        "A Null Pointer Exception (Crash) occurs"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "The `!` operator 'force unwraps' the variable. If you force unwrap something that is nil, it immediately crashes."
                ),
                QuizQuestion(
                    text: "Which of these is a common trigger for a Null Pointer Exception?",
                    options: [
                        "Adding 1 + 1",
                        "Searching a database for a user that doesn't exist, and trying to read their email",
                        "Declaring a variable twice"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "If the database returns nothing (Null), attempting to read a property (like email) on that 'nothing' causes a crash."
                ),
                QuizQuestion(
                    text: "What is 'Optional Unwrapping' (e.g., `if let` in Swift)?",
                    options: [
                        "A way to skip compiling code",
                        "A safe way to check if a value exists before using it, avoiding null pointers",
                        "A method to delete variables"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "It securely looks inside the variable. If it's Null, it skips the code block. If it has a value, it executes it safely."
                ),
                QuizQuestion(
                    text: """
Match the error consequence:
\"Fatal error: Unexpectedly found nil while unwrapping an Optional value\"
""",
                    options: [
                        "The compiler refuses to build",
                        "The application instantly crashes and closes",
                        "The screen turns blue"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Null Pointers are severe Runtime exceptions. If unhandled, the OS immediately terminates the app."
                )
            ]
        ),
        
        ErrorItem(
            id: "arithmetic-exception",
            title: "Arithmetic Exception",
            category: .runTime,
            subheadline: "Impossible mathematical operations like division by zero.",
            definition: "An Arithmetic Exception is thrown when the program performs an illegal mathematical operation, most commonly division by zero.",
            commonCauses: [
                "Dividing by a variable that became `0` at runtime, e.g. `total / quantity` when quantity is 0.",
                "Using `%` with a zero divisor, e.g. `score % 0`.",
                "Integer overflow — calculating beyond `Int.max`."
            ],
            fixTips: [
                "Guard before dividing: `if divisor != 0 { result = total / divisor }`.",
                "Validate numeric user inputs before calculations.",
                "Use safe overflow operators like `&+` when near integer limits."
            ],
            animationType: .divisionByZero,
            quizQuestions: [
               QuizQuestion(
                    text: "What will happen if you attempt to calculate `10 / 0` in most programming languages?",
                    options: [
                        "The result becomes Infinity",
                        "The result becomes 0",
                        "The program throws an Arithmetic Exception"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Dividing by zero is mathematically undefined, causing the language runtime to throw a fatal Arithmetic Exception."
                ),
                QuizQuestion(
                    text: """
Which of the following lines causes an Arithmetic Exception?
let x = 100
let y = 0
let z = x * y
let final = x / y
""",
                    options: [
                        "let z = x * y",
                        "let final = x / y",
                        "let y = 0"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Multiplying by zero is valid (it equals 0). Dividing by zero (`x / y`) triggers the crash."
                ),
                QuizQuestion(
                    text: "How can you safely prevent a 'Divide by Zero' exception?",
                    options: [
                        "Wrap the code in a `for` loop",
                        "Check `if divisor != 0` before attempting the division",
                        "Change all variables to Strings"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Always validate that the number you are dividing by is not exactly 0 before executing the math."
                ),
                QuizQuestion(
                    text: "Does `x % 0` (Modulo zero) cause an Arithmetic Exception?",
                    options: [
                        "No, it returns 0",
                        "No, it returns x",
                        "Yes, Modulo by zero is also an invalid mathematical operation"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Modulo calculates the remainder of division. Since you can't divide by zero, you also can't modulo by zero."
                ),
                QuizQuestion(
                    text: "What type of error is an Arithmetic Exception?",
                    options: [
                        "A Compile-Time Error",
                        "A Runtime Error",
                        "A Logical Sandbox Error"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Because variables (like `y`) might only become `0` while the app is running (e.g., from user input), the compiler can't catch it beforehand. It crashes at runtime."
                ),
                QuizQuestion(
                    text: "Besides dividing by zero, what is another common cause of an Arithmetic Exception?",
                    options: [
                        "Integer Overflow (calculating a number larger than the variable type can store)",
                        "Adding negative numbers",
                        "Using variables with long names"
                    ],
                    correctAnswerIndex: 0,
                    explanation: "If an Integer can only hold up to 2 billion, and you calculate 3 billion, it 'overflows', causing an Arithmetic Exception in many languages."
                )
            ]
        ),
        
        ErrorItem(
            id: "index out of bounds",
            title: "Index Out of Bounds",
            category: .runTime,
            subheadline: "Accessing an array or list outside its valid limits.",
            definition: "An Index Out of Bounds error occurs when code attempts to access an element at an index that exceeds the valid range of a collection.",
            commonCauses: [
                "Off-by-one: `i <= array.count` goes one step too far.",
                "Hardcoding an index without checking the array has enough items.",
                "Accessing `array[0]` or `array.last!` on an empty array."
            ],
            fixTips: [
                "Check `i < array.count` before subscripting.",
                "Use `array.first` and `array.last` — they return an Optional, not a crash.",
                "Prefer `for item in array` over index-based loops to avoid index math."
            ],
            animationType: .outOfBounds,
            quizQuestions: [
                QuizQuestion(
                    text: "If an array has 4 items, what is the valid index range? (0-indexed)",
                    options: [
                        "1 to 4",
                        "0 to 4",
                        "0 to 3"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "In a 0-indexed array with 4 items, the valid indices are 0, 1, 2, and 3."
                ),
                QuizQuestion(
                    text: """
What happens when this code runs?
let colors = [\"Red\", \"Blue\", \"Green\"]
print(colors[3])
""",
                    options: [
                        "It prints \"Green\"",
                        "It prints nothing",
                        "Index Out of Bounds crash"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "The array has 3 items (indices 0, 1, 2). Attempting to read index 3 is outside the valid boundary."
                ),
                QuizQuestion(
                    text: "Which loop condition is DANGEROUS and frequently causes an Index Out of Bounds error?",
                    options: [
                        "for i in 0..<array.count",
                        "while i < array.count",
                        "while i <= array.count"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Using `<=` allows `i` to equal the exact `count` of the array. Since arrays are 0-indexed, the highest valid index is `count - 1`."
                ),
                QuizQuestion(
                    text: "How should you safely retrieve the first item of an array that might be empty?",
                    options: [
                        "array[0]",
                        "array[-1]",
                        "Check `!array.isEmpty` first, or use a safe accessor like `array.first`"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "If you call `array[0]` on an empty array, it crashes. Safe accessors or pre-checks prevent this."
                ),
                QuizQuestion(
                    text: """
Match the error consequence:
\"Fatal error: Index out of range\"
""",
                    options: [
                        "The app instantly crashes and terminates",
                        "The app skips the line of code",
                        "The compiler refuses to build"
                    ],
                    correctAnswerIndex: 0,
                    explanation: "Out of Bounds is a critical memory safety violation. Swift and similar languages intentionally crash the app immediately."
                ),
                QuizQuestion(
                    text: "If `count` is 10, what is the absolute last valid index you can access in a 0-indexed language?",
                    options: [
                        "10",
                        "9",
                        "11"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Indices go from 0 up to (count - 1). Therefore, 9 is the last valid box."
                )
            ]
        ),
        
        ErrorItem(
            id: "Infinite loop",
            title: "Infinite Loop",
            category: .logicalSystem,
            subheadline: "A loop condition that never evaluates to false.",
            definition: "An Infinite Loop is a logical error where a loop's termination condition is never satisfied, causing it to execute indefinitely.",
            commonCauses: [
                "Forgetting `i += 1` inside the loop so the counter never changes.",
                "An exit condition that can mathematically never be true.",
                "`while true` with no reachable `break` or `return`."
            ],
            fixTips: [
                "Trace the loop: does each iteration move the variable toward the exit?",
                "Log the counter each iteration to catch values that aren't changing.",
                "Add a max-iteration cap (`if count > 10000 { break }`) while debugging."
            ],
            animationType: .infiniteLoop,
            quizQuestions: [
               QuizQuestion(
                    text: "What happens when an Infinite Loop occurs on the main thread?",
                    options: [
                        "The app successfully closes itself",
                        "The app's UI freezes and becomes unresponsive",
                        "A syntax error is thrown"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "An infinite loop monopolizes the CPU thread it runs on, which completely freezes the UI if it happens on the main thread."
                ),
                QuizQuestion(
                    text: """
Why is this loop infinite?
var i = 0
while i < 10 {
    print("Loading...")
}
""",
                    options: [
                        "Because i starts at 0",
                        "Because 10 is too big",
                        "Because i is never incremented (increased) inside the loop"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Since `i` never gets changed to 1, 2, 3... it will always be less than 10, meaning the loop runs forever."
                ),
                QuizQuestion(
                    text: "What is the key to preventing an infinite `while` loop?",
                    options: [
                        "Using `while true`",
                        "Ensuring the exit condition is eventually met",
                        "Deleting the condition"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The logic inside the loop must actively work towards making the initial `while` statement evaluate to `false`."
                ),
                QuizQuestion(
                    text: "Can a `while true` loop ever be safely used?",
                    options: [
                        "No, it always crashes",
                        "Yes, but only if you have a reachable `break` statement inside",
                        "Yes, the compiler will stop it automatically after 1000 runs"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "While risky, `while true` is valid if there are internal checks (like `if x == 5 { break }`) that manually stop the loop."
                ),
                QuizQuestion(
                    text: """
Match the error state:
\"The application is unresponsive and CPU usage is locked at 100%\"
""",
                    options: [
                        "A Null Pointer Exception",
                        "A Memory Leak",
                        "An Infinite Loop"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Infinite loops don't usually 'crash' outright. They just monopolize the CPU, causing the app to freeze completely."
                ),
                QuizQuestion(
                    text: "Which type of error is an Infinite Loop classified under?",
                    options: [
                        "Compile-Time Error",
                        "Logical Error",
                        "Syntax Error"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The code is technically written perfectly and legally, so the compiler doesn't care. It's a flaw in your human logic."
                )
            ]
        ),
        
        ErrorItem(
            id: "Stack overflow",
            title: "Stack Overflow",
            category: .logicalSystem,
            subheadline: "Exhausting memory with infinitely deep recursion.",
            definition: "A Stack Overflow occurs when recursive function calls exceed the available call stack memory, typically due to a missing or unreachable base case.",
            commonCauses: [
                "No base case in a recursive function, so it never stops.",
                "A base case that is never actually reached by the incoming values.",
                "Mutual recursion — A calls B, B calls A, with no stop condition."
            ],
            fixTips: [
                "Every recursive function needs a base case that returns immediately.",
                "Add `print(n)` at the top to watch the value approach the base case.",
                "For deep operations, use a `while` loop with an explicit stack instead."
            ],
            animationType: .stackOverflow,
            quizQuestions: [
               QuizQuestion(
                    text: "What is a 'base case' in the context of preventing Stack Overflows?",
                    options: [
                        "A starting variable",
                        "A condition that stops a recursive function from calling itself",
                        "The bottom of the UI stack"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "A base case is the condition where a recursive function simply returns a value instead of making another recursive call."
                ),
                QuizQuestion(
                    text: "What is 'Recursion'?",
                    options: [
                        "When a variable deletes itself",
                        "When a function calls itself from within its own code block",
                        "When an array goes out of bounds"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Recursion is the process of a function calling itself to break down a complex problem (like calculating strictly layered math, or traversing a file tree)."
                ),
                QuizQuestion(
                    text: """
Why will this code cause a Stack Overflow?
func count() {
    print("Counting")
    count()
}
""",
                    options: [
                        "It has a syntax error",
                        "It has no 'base case' to stop calling itself",
                        "It uses the print function wrong"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The function calls itself indefinitely. Each call is added to the Call Stack until the system runs out of memory."
                ),
                QuizQuestion(
                    text: "What exactly is 'Overflowing' in a Stack Overflow error?",
                    options: [
                        "The battery limit",
                        "The Hard Drive storage limit",
                        "The Call Stack (a limited block of RAM reserved for tracking active functions)"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "The OS only allocates a small amount of memory for the Call Stack. Deep recursion exhausts this limited space very quickly."
                ),
                QuizQuestion(
                    text: "What is 'Mutual Recursion'?",
                    options: [
                        "A compiler feature",
                        "When Function A calls Function B, and Function B calls Function A endlessly",
                        "A safe way to loop"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "This is a sneaky way to trigger a Stack Overflow, as the stack fills up with A, B, A, B without reaching a base case."
                ),
                QuizQuestion(
                    text: "How do you fundamentally fix a Stack Overflow?",
                    options: [
                        "Delete the app",
                        "Ensure recursive functions have an exit condition (base case), or rewrite using a standard loop",
                        "Allocate more data into variables"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Either fix the base case logic so it exits properly, or convert the recursive algorithm into a standard iterative (for/while) loop."
                )
            ]
        ),
        
        ErrorItem(
            id: "memory-leak",
            title: "Memory Leak",
            category: .logicalSystem,
            subheadline: "Allocated memory that is never returned to the system.",
            definition: "A Memory Leak occurs when allocated memory is never released, causing the application's memory usage to grow until the OS forcefully terminates it.",
            commonCauses: [
                "A retain cycle: Object A holds B, B holds A — neither is ever released.",
                "Appending to a global array or cache without ever clearing it.",
                "A strong `self` capture in a closure that outlives the owning view."
            ],
            fixTips: [
                "Use `weak var` or `unowned` to break retain cycles.",
                "Capture `self` weakly in closures: `[weak self] in self?.update()`.",
                "Profile in Xcode Instruments → Leaks to find unreleased objects."
            ],
            animationType: .memoryLeak,
            quizQuestions: [
               QuizQuestion(
                    text: "What is the ultimate consequence of a severe memory leak?",
                    options: [
                        "The CPU burns out",
                        "The application eventually crashes with an OutOfMemoryError",
                        "The garbage collector runs faster"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "As the app continuously requests more memory without returning any, the OS will eventually terminate it when memory is exhausted (OutOfMemoryError)."
                ),
                QuizQuestion(
                    text: "What is a 'Retain Cycle' (or Strong Reference Cycle) in Swift / iOS?",
                    options: [
                        "When an array gets too big",
                        "When Object A points to Object B, and Object B points back to Object A, keeping them both alive forever",
                        "When a loop repeats infinitely"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Because neither object can be deleted while the other is looking at it, memory is leaked because they hold each other hostage."
                ),
                QuizQuestion(
                    text: "How do you break a Retain Cycle in Swift to prevent a Memory Leak?",
                    options: [
                        "Use the `weak` or `unowned` keyword on one of the references",
                        "Delete the objects manually",
                        "Wrap them in a `while` loop"
                    ],
                    correctAnswerIndex: 0,
                    explanation: "A `weak` reference doesn't strictly hold the object alive, breaking the cycle and allowing memory to be freed."
                ),
                QuizQuestion(
                    text: "Which of these is NOT an example of a Memory Leak?",
                    options: [
                        "A global array that code keeps appending to but never clearing",
                        "Opening a large database file but never calling `.close()`",
                        "A temporary integer variable declared inside a tiny function"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Temporary variables inside functions are automatically cleaned up when the function finishes running (popped off the stack)."
                ),
                QuizQuestion(
                    text: "What tool helps developers find Memory Leaks in Xcode?",
                    options: [
                        "The Syntax Highlighter",
                        "Instruments (specifically the Leaks / Allocations profile)",
                        "The Storyboard"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "Instruments allows you to graphically trace memory allocation and automatically flags leaked memory blocks."
                ),
                QuizQuestion(
                    text: """
Match the error:
\"Terminated due to memory issue\"
""",
                    options: [
                        "The user clicked exit",
                        "The syntax was incorrect",
                        "The Operating System forcefully killed the app because it hoarded too much RAM"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "iOS fiercely protects device memory. If an app leaks and requests too much, iOS instantly terminates it to save the phone."
                )
            ]
        ),
        
        ErrorItem(
            id: "thread-deadlock",
            title: "Thread Deadlock",
            category: .logicalSystem,
            subheadline: "Multiple threads permanently waiting on each other.",
            definition: "A Thread Deadlock occurs when two or more threads are permanently blocked, each waiting for a resource held by the other.",
            commonCauses: [
                "Thread A holds Lock 1 and waits for Lock 2; Thread B holds Lock 2 and waits for Lock 1.",
                "Calling `DispatchQueue.main.sync {}` from the main thread — it waits for itself.",
                "Acquiring locks in different orders across threads, creating circular dependencies."
            ],
            fixTips: [
                "Always acquire locks in the same fixed order across all threads.",
                "Use `.async` not `.sync` when dispatching back to the main queue.",
                "Prefer `async`/`await` and Swift Actors over manual locks."
            ],
            animationType: .threadDeadlock,
            quizQuestions: [
               QuizQuestion(
                    text: "Which of the following describes a Thread Deadlock?",
                    options: [
                        "A single thread running an infinite loop",
                        "A thread crashing due to a null pointer",
                        "Two threads permanently waiting for locks held by each other"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "In a deadlock, at least two threads are completely stuck waiting on each other's resources, ceasing execution completely without raising an immediate exception."
                ),
                QuizQuestion(
                    text: "What is the classic 'Dining Philosophers Problem' attempting to illustrate?",
                    options: [
                        "Syntax errors in AI logic",
                        "How memory leaks happen in C++",
                        "The danger of Deadlocks and Resource Starvation in concurrent programming"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "It's a famous analogy where everyone picks up one fork and waits forever for the person next to them to drop the other fork (Deadlock)."
                ),
                QuizQuestion(
                    text: """
Thread A locks Resource 1. Thread B locks Resource 2. 
Then, A asks for Resource 2, and B asks for Resource 1. What happens?
""",
                    options: [
                        "Thread A wins",
                        "Thread B wins",
                        "Deadlock: They both freeze indefinitely waiting for each other"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Because neither will let go of what they have until they get what they want, they are permanently deadlocked."
                ),
                QuizQuestion(
                    text: "What is the most common way to completely avoid Deadlocks?",
                    options: [
                        "Only run code on a single thread forever",
                        "Ensure all threads always acquire multiple locks in the exact same order globally",
                        "Don't use memory"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "If Thread A and Thread B are both required to ask for Resource 1 *first* before asking for Resource 2, a circular deadlock cannot happen."
                ),
                QuizQuestion(
                    text: "What happens to the user experience if the Main (UI) Thread deadlocks with a Background Thread?",
                    options: [
                        "The app continues securely",
                        "The screen freezes and ignores all touches (App hangs)",
                        "A syntax error pops up"
                    ],
                    correctAnswerIndex: 1,
                    explanation: "The main thread is responsible for drawing loops and touches. If it gets deadlocked, the entire app visually freezes."
                ),
                QuizQuestion(
                    text: "Which programming technique helps safely coordinate access to shared resources without deadlocking?",
                    options: [
                        "Global Variables",
                        "Infinite Loops",
                        "Grand Central Dispatch (GCD) Queues or safe Actor models"
                    ],
                    correctAnswerIndex: 2,
                    explanation: "Modern languages provide safe concurrency models like Dispatch Queues or Swift Data Actors to serialize access and prevent raw lock issues."
                )
            ]
        )
    ]
    
    static func masteryQuiz(for category: ErrorCategory) -> ErrorItem {
        let categoryErrors = allErrors.filter { $0.category == category }
        var mixedQuestions: [QuizQuestion] = []
        for error in categoryErrors {
            mixedQuestions.append(contentsOf: error.quizQuestions)
        }
        mixedQuestions.shuffle()
        
        if mixedQuestions.count > 10 {
            mixedQuestions = Array(mixedQuestions.prefix(10))
        }
        
        let title: String
        let id: String
        switch category {
        case .compileTime: 
            title = "Compile Time Master"
            id = "mastery-compile"
        case .runTime: 
            title = "Run Time Master"
            id = "mastery-runtime"
        case .logicalSystem: 
            title = "System Master"
            id = "mastery-system"
        }
        
        return ErrorItem(
            id: id,
            title: title,
            category: category,
            subheadline: "Mixed Mastery Quiz",
            definition: "Test your complete knowledge of \(category.rawValue) errors.",
            commonCauses: [],
            fixTips: [],
            animationType: categoryErrors.first?.animationType ?? .syntaxError,
            quizQuestions: mixedQuestions
        )
    }
}
