import SwiftUI

struct RedeclarationVariableSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case error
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
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " loginUser", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "username", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "\"swift_fan\"", color: VSColor.string)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(\"Logging in \", ", color: VSColor.string), CodeToken(text: "username", color: VSColor.variable), CodeToken(text: ")", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "username", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "\"admin\"", color: VSColor.string)]),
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

extension RedeclarationVariableSimulationView {
    var animationView: some View {
        VStack(spacing: 10) {

            // First declaration
            VStack(spacing: 4) {
                Text("Memory : 0x01")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(white: 0.15))
                        .frame(width: 210, height: 48)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.accentColor, lineWidth: 1.5))
                    HStack(spacing: 6) {
                        Text("let username")
                            .font(.caption2.monospaced())
                            .foregroundColor(.pink)
                        Text("=")
                            .font(.caption2.monospaced())
                            .foregroundColor(.gray)
                        Text("\"swift_fan\"")
                            .font(.caption2.monospaced())
                            .foregroundColor(.orange)
                    }
                }
            }
            .opacity(currentLine >= 1 ? 1 : 0)

            // Connector line
            Rectangle()
                .fill(Color.accentColor.opacity(0.3))
                .frame(width: 2, height: 12)
                .opacity(currentLine >= 3 ? 1 : 0)

            // Redeclaration attempt
            VStack(spacing: 4) {
                Text("Memory : 0x01")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(status == .error ? .red : .gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(white: 0.15))
                        .frame(width: 210, height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(status == .error ? Color.red : Color.accentColor, lineWidth: 1.5)
                        )
                    HStack(spacing: 6) {
                        Text("let username")
                            .font(.caption2.monospaced())
                            .foregroundColor(status == .error ? .red : .pink)
                        Text("=")
                            .font(.caption2.monospaced())
                            .foregroundColor(.gray)
                        Text("\"admin\"")
                            .font(.caption2.monospaced())
                            .foregroundColor(status == .error ? .red : .orange)
                    }
                    if status == .error {
                        Image(systemName: "rectangle.on.rectangle.fill")
                            .font(.headline.bold())
                            .foregroundColor(.orange)
                            .shadow(color: .red, radius: 8)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 10)
                    }
                }
            }
            .opacity(currentLine >= 3 ? 1 : 0)
            .offset(x: shakeOffset)
        }
        .animation(.spring(), value: currentLine)
        .animation(.spring(), value: status)
    }
}

@MainActor
extension RedeclarationVariableSimulationView {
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
                    withAnimation { outputLines.append(("username = \"swift_fan\"", false)) }
                } else if timerTick == 2 {
                    currentLine = 2
                    withAnimation { outputLines.append(("Logging in swift_fan", false)) }
                } else if timerTick == 3 {
                    currentLine = 3
                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("error: invalid redeclaration of 'username'", true)) }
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


