import SwiftUI
@MainActor
struct ArithmeticErrorSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case dividing
        case error
        case success
    }
    
    let executionSpeed: Double = 0.8
    
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var flash = false
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var simulationTask: Task<Void, Never>?
    @State private var divisorValue: String = "0"
    @State private var outputLines: [(text: String, isError: Bool)] = []

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " share", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "cookies", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "10", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "children", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "0", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "result", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "cookies", color: VSColor.variable), CodeToken(text: " / ", color: VSColor.punct), CodeToken(text: "children", color: VSColor.variable)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "result", color: VSColor.variable), CodeToken(text: ")", color: VSColor.punct)]),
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

extension ArithmeticErrorSimulationView {
    var animationView: some View {
        HStack(spacing: 30) {
            // Dividend (10)
            VStack {
                Text("cookies")
                    .font(.caption)
                    .foregroundColor(.gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(white: 0.2))
                        .frame(width: 70, height: 70)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 2))
                    Text("10")
                        .font(.title2.bold())
                        .foregroundColor(.accentColor)
                }
            }
            .opacity(currentLine >= 1 ? 1 : 0)
            
            Text("÷")
                .font(.largeTitle.bold())
                .scaleEffect(1.2)
                .foregroundColor(status == .error ? .red : .gray)
                .scaleEffect(status == .dividing ? 1.5 : 1.0)
                .opacity(currentLine >= 4 ? 1 : 0)
            
            // Divisor (0)
            VStack {
                Text("children")
                    .font(.caption)
                    .foregroundColor(.gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(status == .error ? Color.red.opacity(0.2) : Color(white: 0.2))
                        .frame(width: 70, height: 70)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(status == .error ? Color.red : (status == .success ? Color.accentColor : Color.orange), lineWidth: 2))
                    
                    if status == .error {
                        Image(systemName: "divide.circle.fill")
                            .font(.title)
                            .foregroundColor(.orange)
                    } else {
                        Text(divisorValue)
                            .font(.title2.bold())
                            .foregroundColor(.orange)
                    }
                }
            }
            .opacity(currentLine >= 3 ? 1 : 0)
            .offset(x: shakeOffset)
            
            // Equals
            Text("=")
                .font(.title.bold())
                .foregroundColor(.gray)
                .opacity(currentLine >= 3 ? 1 : 0)
                
            // Result (Crash)
            VStack {
                Text("result")
                    .font(.caption)
                    .foregroundColor(.gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: (status == .success ? [] : [5])))
                        .frame(width: 70, height: 70)
                        .foregroundColor(status == .success ? .accentColor : .gray.opacity(0.5))
                    
                    Text(status == .success ? "5" : "?")
                        .font(.title2.bold())
                        .foregroundColor(status == .success ? .accentColor : .gray.opacity(0.5))
                }
            }
            .opacity(currentLine >= 3 ? 1 : 0)
        }
        .animation(.spring(), value: currentLine)
        .animation(.spring(), value: status)
    }
}

@MainActor
extension ArithmeticErrorSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        shakeOffset = 0
        flash = false
        divisorValue = "0"
        outputLines = []

        simulationTask = Task { @MainActor in
            var timerTick = 0
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { break }

                timerTick += 1
                if timerTick == 1 {
                    currentLine = 1
                    withAnimation { outputLines.append(("cookies = 10", false)) }
                } else if timerTick == 2 {
                    currentLine = 2
                    withAnimation { outputLines.append(("children = 0", false)) }
                } else if timerTick == 3 {
                    currentLine = 3
                    status = .dividing
                    withAnimation { outputLines.append(("result = 10 / 0  →  dividing...", false)) }
                } else if timerTick == 4 {
                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("Fatal error: Division by zero", true)) }
                    triggerShake()
                    
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    if !Task.isCancelled { flash = false }
                    break
                }
            }
        }
    }
    func triggerShake() {
        Task { @MainActor in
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
    
    func restart(isFixed: Bool = false) {
        startExecution(isFixed: isFixed)
    }
}

