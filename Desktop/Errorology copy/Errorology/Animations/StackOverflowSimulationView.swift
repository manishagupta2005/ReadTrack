import SwiftUI

struct StackOverflowSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case overflow
        case error
    }
    let executionSpeed: Double = 0.6
    private let capacity = 5
    private let slotHeight: CGFloat = 30
    private let slotWidth: CGFloat = 200
    private let slotSpacing: CGFloat = 6
    @State private var status: AppStatus = .idle
    @State private var moveBufferToCenter = false
    @State private var shakeOffset: CGFloat = 0
    @State private var buffer: [Int] = []
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var currentValue: Int = 5
    @State private var currentLine: Int = -1
    @State private var hasStarted = false
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func ", color: VSColor.keyword), CodeToken(text: "factorial", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "_ n", color: VSColor.variable), CodeToken(text: ": ", color: VSColor.punct), CodeToken(text: "Int", color: VSColor.type), CodeToken(text: ") -> ", color: VSColor.punct), CodeToken(text: "Int", color: VSColor.type), CodeToken(text: " {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "return ", color: VSColor.keyword), CodeToken(text: "n", color: VSColor.variable), CodeToken(text: " * ", color: VSColor.punct), CodeToken(text: "factorial", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "n", color: VSColor.variable), CodeToken(text: " - ", color: VSColor.punct), CodeToken(text: "1", color: VSColor.number), CodeToken(text: ")", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "}", color: VSColor.punct)]),
            CodeLine([CodeToken(text: " ", color: VSColor.plain)]),
            CodeLine([CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "factorial", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "\(currentValue)", color: VSColor.number), CodeToken(text: "))", color: VSColor.punct)])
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
                
                stackView
            }
        }
       
    }
}

extension StackOverflowSimulationView {
    
    var stackView: some View {
        
        ZStack {
            
            VStack(spacing: slotSpacing) {
                ForEach((0..<capacity).reversed(), id: \.self) { index in
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                            .frame(width: slotWidth, height: slotHeight)
                        
                        if index < buffer.count {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.accentColor.opacity(0.2))
                                .frame(width: slotWidth, height: slotHeight)
                                .overlay(
                                    Text("factorial(\(buffer[index]))")
                                        .font(.caption2.monospaced().bold())
                                        .foregroundColor(.white)
                                )
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
            }
            .padding()
            .background(stackBackground)
            .scaleEffect(buffer.count == capacity ? 0.95 : 1)
            .animation(.spring(), value: buffer.count)
            
            if status == .overflow || status == .error {
                overflowBlock
            }
        }
        .padding(moveBufferToCenter ? 0 : 12)
        .scaleEffect(moveBufferToCenter ? 1.2 : 1.0)
        .offset(x: shakeOffset, y: 0)
        .animation(.spring(), value: moveBufferToCenter)
    }
    
    // Extracted out the shape background to reduce the expression complexity
    var stackBackground: some View {
        Path { path in
            let w = slotWidth + 30
            let h = CGFloat(capacity) * (slotHeight + slotSpacing) + 30
            let r: CGFloat = 12
            
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: h - r))
            path.addArc(center: CGPoint(x: r, y: h - r), radius: r, startAngle: .degrees(180), endAngle: .degrees(90), clockwise: true)
            path.addLine(to: CGPoint(x: w - r, y: h))
            path.addArc(center: CGPoint(x: w - r, y: h - r), radius: r, startAngle: .degrees(90), endAngle: .degrees(0), clockwise: true)
            path.addLine(to: CGPoint(x: w, y: 0))
        }
        .stroke(status == .error ? Color.red : Color.accentColor, lineWidth: 3)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(white: 0.15))
                .padding(.top, 4)
        )
    }
    
    // Extracted out the overflow block for the same reason
    var overflowBlock: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.red.opacity(0.8))
            .frame(width: slotWidth, height: slotHeight)
            .overlay(
                VStack(spacing: 4) {
                    Image(systemName: "tray.full.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                    Text("factorial(0)")
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundColor(.white)
                }
            )
            .offset(x: status == .error ? 80 : 0, y: status == .overflow ? -140 : 250)
            .rotationEffect(.degrees(status == .error ? 30 : 0))
            .opacity(status == .error ? 0 : 1)
            .animation(.easeIn(duration: 0.6), value: status)
    }
}

@MainActor
extension StackOverflowSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        moveBufferToCenter = false
        shakeOffset = 0
        buffer = []
        currentValue = 5
        outputLines = []

        simulationTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { break }

                if buffer.count < capacity {
                    let callVal = currentValue
                    withAnimation(.spring()) { buffer.append(callVal) }
                    withAnimation { outputLines.append(("factorial(\(callVal)) called", false)) }
                    currentValue -= 1
                } else {
                    status = .overflow
                    flash = true
                    withAnimation { outputLines.append(("Stack Overflow: call stack exhausted", true)) }
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    if !Task.isCancelled { flash = false }

                    withAnimation { moveBufferToCenter = true }

                    try? await Task.sleep(nanoseconds: 400_000_000)
                    if Task.isCancelled { break }
                    triggerShake()

                    try? await Task.sleep(nanoseconds: 800_000_000)
                    if Task.isCancelled { break }
                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    break
                }
            }
        }
    }
    
    func triggerShake() {
        Task { @MainActor in
            let shakes = 12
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

