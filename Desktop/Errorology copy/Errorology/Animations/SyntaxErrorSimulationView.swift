import SwiftUI

struct SyntaxErrorSimulationView: View {

    enum AppStatus { case idle, scanning, error, success }

    let executionSpeed: Double = 0.7

    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var hasStarted = false
    @State private var shakeOffset: CGFloat = 0
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " greet", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "name", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "String", color: VSColor.type), CodeToken(text: ") {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "a", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "5", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "b", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "10", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "sum", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "a", color: VSColor.variable), CodeToken(text: " + ", color: VSColor.punct), CodeToken(text: "b", color: VSColor.variable)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "\"Sum = \"", color: status == .error ? .red : VSColor.string), CodeToken(text: ", ", color: VSColor.punct), CodeToken(text: "sum", color: status == .error ? .red : VSColor.variable), CodeToken(text: status == .error ? "  ← missing )" : "", color: status == .error ? .red : VSColor.plain)]),
            CodeLine([CodeToken(text: "}", color: VSColor.punct)])
        ]
    }

    var body: some View {
        SimulationLayoutView(
            codeLines: codeLines,
            currentLine: currentLine,
            hasError: status == .error,
            hasStarted: hasStarted,
            outputLines: outputLines,
            runAction: { isFixed in startExecution(isFixed: isFixed) },
            replayAction: { isFixed in restart(isFixed: isFixed) }
        ) {
            if status == .error {
                VStack(alignment: .leading, spacing: 4) {
                    Text("error: expected ')'")
                        .font(.caption.monospaced())
                        .foregroundStyle(Color(red: 1, green: 0.45, blue: 0.40))
                    Text("  print(\"Sum = \", sum")
                        .font(.caption.monospaced())
                        .foregroundStyle(Color(red: 1, green: 0.45, blue: 0.40))
                    Text("                     ^")
                        .font(.caption.monospaced())
                        .foregroundStyle(Color(red: 1, green: 0.45, blue: 0.40))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else if status == .success {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Compiled successfully!")
                        .font(.caption.monospaced())
                        .foregroundStyle(.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else if status == .scanning {
                HStack(spacing: 8) {
                    ProgressView().scaleEffect(0.7).tint(.accentColor)
                    Text("Compiling...")
                        .font(.caption.monospaced()).foregroundStyle(.secondary)
                }
            } else {
                Text("Press Run to compile")
                    .font(.caption.monospaced()).foregroundStyle(.secondary)
            }
        }
    }
}

@MainActor
extension SyntaxErrorSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .scanning
        currentLine = -1
        shakeOffset = 0
        outputLines = []

        simulationTask = Task { @MainActor in
            let steps: [(line: Int, out: String)] = [
                (0, "func greet(name:) { ... }  ✓"),
                (1, "a = 5"),
                (2, "b = 10"),
                (3, "sum = 15"),
                (4, "error: expected ')'")
            ]

            for step in steps {
                if Task.isCancelled { return }
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { return }

                withAnimation { currentLine = step.line }
                let isErr = step.line == 4
                withAnimation { outputLines.append((text: step.out, isError: isErr)) }

                if isErr {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { status = .error }
                    triggerShake()
                    return
                }
            }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { status = .success }
        }
    }

    func triggerShake() {
        Task { @MainActor in
            for i in 0..<10 {
                shakeOffset = (i % 2 == 0) ? -8 : 8
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
            shakeOffset = 0
        }
    }

    func restart(isFixed: Bool = false) { startExecution(isFixed: isFixed) }
}
