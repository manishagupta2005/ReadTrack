import SwiftUI

struct UndeclaredVariableSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case error
        case success
    }
    
    let executionSpeed: Double = 0.5
    
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " calculateTotal", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "price", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "100", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "tax", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "20", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "total", color: VSColor.type), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "price", color: VSColor.variable), CodeToken(text: " + ", color: VSColor.punct), CodeToken(text: "tax", color: VSColor.variable)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "total", color: VSColor.type), CodeToken(text: ")", color: VSColor.punct)]),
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

extension UndeclaredVariableSimulationView {
    var animationView: some View {
        VStack(spacing: 24) {
            
            // Memory Context Blocks
            HStack(spacing: 20) {
                // Price Memory Block
                VStack {
                    Text("price")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.gray)
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(white: 0.15))
                            .frame(width: 80, height: 80)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accentColor, lineWidth: 2))
                        
                        Text("100")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                    }
                }
                .opacity(currentLine >= 1 ? 1 : 0)
                
                // Tax Memory Block
                VStack {
                    Text("tax")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.gray)
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(white: 0.15))
                            .frame(width: 80, height: 80)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accentColor, lineWidth: 2))
                        
                        Text("20")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                    }
                }
                .opacity(currentLine >= 2 ? 1 : 0)
                
                // Total Ghost Block (missing allocation)
                VStack {
                    Text("total")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(status == .error ? .red : .gray)
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(style: StrokeStyle(lineWidth: 2, dash: (status == .success ? [] : [6])))
                            .frame(width: 80, height: 80)
                            .foregroundColor(status == .error ? .red : (status == .success ? .accentColor : .gray.opacity(0.4)))
                        
                        if status == .error {
                            Image(systemName: "questionmark.app.fill")
                                .font(.title.bold())
                                .foregroundColor(.orange)
                        } else if status == .success {
                            Text("120")
                                .font(.title2.bold())
                                .foregroundColor(.accentColor)
                        } else {
                            Text("NaN")
                                .font(.body.monospaced())
                                .foregroundColor(.gray.opacity(0.4))
                        }
                    }
                }
                .opacity(currentLine >= 3 ? 1 : 0)
                .offset(x: shakeOffset)
            }
            
            // Compiler Error message
            if status == .error {
                HStack {
                    Image(systemName: "questionmark.app.fill")
                        .foregroundColor(.orange)
                    Text("Compiler Error: Cannot find 'total' in scope. Variable is not declared string/int/let/var/etc.")
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.leading)
                }
                .padding(12)
                .background(Color.red.opacity(0.15))
                .cornerRadius(8)
                .frame(maxWidth: 300)
            }
        }
        .animation(.spring(), value: currentLine)
        .animation(.spring(), value: status)
    }
}

@MainActor
extension UndeclaredVariableSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        shakeOffset = 0
        flash = false
        outputLines = []

        simulationTask = Task { @MainActor in
            var timerTick = 0
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { break }
                timerTick += 1

                if timerTick == 1 {
                    currentLine = 1
                    withAnimation { outputLines.append(("price = 100", false)) }
                } else if timerTick == 2 {
                    currentLine = 2
                    withAnimation { outputLines.append(("tax = 20", false)) }
                } else if timerTick == 3 {
                    currentLine = 3
                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("error: use of undeclared identifier 'total'", true)) }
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

