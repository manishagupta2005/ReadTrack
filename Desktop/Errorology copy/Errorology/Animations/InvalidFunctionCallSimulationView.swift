import SwiftUI

struct InvalidFunctionCallSimulationView: View {
    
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
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " sendEmail", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "to", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "String", color: VSColor.type), CodeToken(text: ") {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(\"Sending to \", ", color: VSColor.string), CodeToken(text: "to", color: VSColor.variable), CodeToken(text: ")", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "}", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " main", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "sendEmail", color: VSColor.method), CodeToken(text: "()", color: VSColor.punct)]),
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
            replayAction: { isFixed in restart(isFixed: isFixed) },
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

extension InvalidFunctionCallSimulationView {
    var animationView: some View {
        VStack(spacing: 20) {
            
            // Function Definition Box
            VStack(alignment: .leading, spacing: 6) {
                Text("API / Function Definition")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.gray)
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(white: 0.15))
                        .frame(width: 250, height: 40)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor.opacity(0.5), lineWidth: 1))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "function")
                            .foregroundColor(.orange)
                            .padding(.leading, 12)
                        Text("sendEmail(to: String)")
                            .font(.callout.monospaced())
                            .foregroundColor(.white)
                    }
                }
            }
            
            Image(systemName: "arrow.down")
                .font(.body)
                .foregroundColor(.orange)
            
            // Call Box
            VStack(alignment: .leading, spacing: 6) {
                Text("Your Data")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(status == .error ? .red : .gray)
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(status == .error ? Color.red.opacity(0.1) : Color(white: 0.15))
                        .frame(width: 250, height: 40)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(status == .error ? Color.red : Color.gray, lineWidth: 2))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "function")
                            .foregroundColor(.orange)
                            .padding(.leading, 12)
                        Text("sendEmail()")
                            .font(.callout.monospaced())
                            .foregroundColor(status == .error ? .red : .gray)
                    }
                }
            }
            .offset(x: shakeOffset)
            
            // Compiler Error message
            if status == .error {
                HStack {
                    Image(systemName: "bolt.horizontal.circle.fill")
                        .foregroundColor(.orange)
                    Text("Missing argument for parameter 'to' in call.")
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.leading)
                }
                .padding(10)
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
extension InvalidFunctionCallSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 3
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
                    currentLine = 4
                    withAnimation { outputLines.append(("main() called", false)) }
                } else if timerTick == 2 {
                    currentLine = 5
                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("error: missing argument for parameter 'to'", true)) }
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


