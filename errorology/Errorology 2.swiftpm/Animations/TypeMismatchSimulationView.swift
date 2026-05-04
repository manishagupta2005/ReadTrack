import SwiftUI

struct TypeMismatchSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case assigning
        case error
    }
    
    let executionSpeed: Double = 1.0
    
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var blockOffset = CGSize.zero
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?
    
    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " processText", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "greeting", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "String", color: VSColor.type), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "\"Hello\"", color: VSColor.string)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "length", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "Int", color: VSColor.type), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "greeting", color: VSColor.variable), CodeToken(text: ".count", color: VSColor.method)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "number", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "Int", color: VSColor.type), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "greeting", color: VSColor.variable)]),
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
            runAction: { startExecution() },
            replayAction: { restart() }
        ) {
            ZStack {
                if flash {
                    Color.red.opacity(0.3)
                        .ignoresSafeArea()
                }
                
                animationView
            }
        }
    }
}

extension TypeMismatchSimulationView {
    var animationView: some View {
        HStack(spacing: 50) {
            VStack {
                Text("greeting")
                    .font(.headline)
                    .foregroundColor(.white)
                
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(status == .error ? Color.red.opacity(0.2) : Color(white: 0.15))
                        .frame(width: 80, height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(status == .error ? Color.red : Color.accentColor, lineWidth: 2)
                        )
                    
                    Text("\"Hello\"")
                        .font(.headline.monospaced())
                        .foregroundColor(status == .error ? .red : .accentColor)
                }
                .offset(blockOffset)
                .animation(.easeInOut(duration: 0.5), value: blockOffset)
                
                Text("String")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .zIndex(1)
            VStack {
                Text("number")
                    .font(.headline)
                    .foregroundColor(.white)
                
                ZStack {
                    Circle()
                        .strokeBorder(style: StrokeStyle(lineWidth: 3, dash: [6]))
                        .frame(width: 90, height: 90)
                        .foregroundColor(status == .error ? .red : .accentColor)
                    
                    if status == .error {
                        Image(systemName: "arrow.up.right.circle")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                    } else {
                        Text("0")
                            .font(.headline)
                            .foregroundColor(.gray.opacity(0.5))
                    }
                }
                
                Text("int")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .offset(x: shakeOffset)
            .animation(.spring(), value: status)
            .zIndex(0)
        }
    }
}

@MainActor
extension TypeMismatchSimulationView {
    func startExecution() {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        shakeOffset = 0
        flash = false
        blockOffset = CGSize.zero
        outputLines = []

        simulationTask = Task { @MainActor in
            var lineIdx = 0
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { break }

                lineIdx += 1
                if lineIdx == 1 {
                    currentLine = 1
                    withAnimation { outputLines.append(("greeting = \"Hello\"", false)) }
                } else if lineIdx == 2 {
                    currentLine = 2
                    withAnimation { outputLines.append(("length = 5", false)) }
                } else if lineIdx == 3 {
                    currentLine = 3
                    status = .assigning
                    blockOffset = CGSize(width: 100, height: 0)

                    try? await Task.sleep(nanoseconds: 600_000_000)
                    if Task.isCancelled { break }

                    blockOffset = CGSize(width: 40, height: 0)
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("error: cannot convert 'String' to 'Int'", true)) }
                    triggerShake()

                    try? await Task.sleep(nanoseconds: 400_000_000)
                    if !Task.isCancelled {
                        blockOffset = CGSize.zero
                        flash = false
                    }
                    break
                }
            }
        }
    }
    func triggerShake() {
        simulationTask = Task { @MainActor in
            let shakes = 10
            let amplitude: CGFloat = 8
            for i in 0..<shakes {
                if Task.isCancelled { break }
                shakeOffset = (i % 2 == 0) ? -amplitude : amplitude
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
            shakeOffset = 0
        }
    }
    
    func restart() {
        startExecution()
    }
}

