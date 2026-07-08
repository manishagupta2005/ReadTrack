import SwiftUI

extension Color {
    static let npCardBackground = Color(white: 0.15)
}

struct NullPointerSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case targetCreated
        case error
    }
    let executionSpeed: Double = 0.8
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var pointerOffset: CGFloat = -100
    @State private var pointerVisible = false
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " fetchUser", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "var ", color: VSColor.keyword), CodeToken(text: "name", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "String", color: VSColor.type), CodeToken(text: "? = ", color: VSColor.punct), CodeToken(text: "nil", color: VSColor.keyword)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "len", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "name", color: VSColor.variable), CodeToken(text: "!", color: VSColor.punct), CodeToken(text: ".count", color: VSColor.method)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "len", color: VSColor.variable), CodeToken(text: ")", color: VSColor.punct)]),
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

extension NullPointerSimulationView {
    var animationView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("name")
                    .font(.headline)
                    .foregroundColor(.white)
                
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.accentColor, lineWidth: 2)
                    .frame(width: 80, height: 40)
                    .overlay(
                        Text("ptr")
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                    )
                    .background(Color.npCardBackground)
            }
            Image(systemName: "arrow.right")
                .font(.title)
                .foregroundColor(.orange)
                .opacity(pointerVisible ? 1 : 0)
                .offset(x: pointerOffset)
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: pointerOffset)
                .animation(.easeInOut(duration: 0.2), value: pointerVisible)
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5]))
                    .foregroundColor(status == .error ? .red : .gray)
                    .frame(width: 100, height: 100)
                    .overlay(
                        Text(status == .targetCreated ? "null" : (status == .error ? "CRASH" : "void"))
                            .font(.headline)
                            .foregroundColor(status == .error ? .red : .gray)
                    )
                
                if status == .error {
                    Image(systemName: "link.slash.circle.fill")
                        .resizable()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.orange)
                        .scaleEffect(1.2)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .offset(x: shakeOffset)
            .animation(.spring(), value: status)
        }
        .padding()
    }
}

@MainActor
extension NullPointerSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        pointerVisible = false
        pointerOffset = -100
        shakeOffset = 0
        currentLine = 0
        outputLines = []

        simulationTask = Task { @MainActor in
            var lineIdx = 0
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { break }

                lineIdx += 1
                if lineIdx == 1 {
                    currentLine = 1
                    status = .targetCreated
                    withAnimation { outputLines.append(("name = nil", false)) }
                } else if lineIdx == 2 {
                    currentLine = 2
                    pointerVisible = true
                    withAnimation { pointerOffset = 0 }

                    try? await Task.sleep(nanoseconds: 500_000_000)
                    if Task.isCancelled { break }

                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("Fatal error: force unwrap of nil Optional", true)) }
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
            let amplitude: CGFloat = 6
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

