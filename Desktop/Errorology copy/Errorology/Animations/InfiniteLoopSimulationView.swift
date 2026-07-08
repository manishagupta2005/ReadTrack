import SwiftUI

struct InfiniteLoopSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case spinning
        case error
    }
    
    let executionSpeed: Double = 0.5
    
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var rotationAngle: Double = 0
    @State private var loopCount: Int = 0
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var cpuUsage: Double = 2.0
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " fly", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "fuel", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "10", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "while ", color: VSColor.keyword), CodeToken(text: "fuel ", color: VSColor.variable), CodeToken(text: "> ", color: VSColor.punct), CodeToken(text: "0", color: VSColor.number), CodeToken(text: " {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "    ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "\"Flying\"", color: VSColor.string), CodeToken(text: ")", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  }", color: VSColor.punct)]),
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

extension InfiniteLoopSimulationView {
    var animationView: some View {
        VStack(spacing: 20) {
            HStack(spacing: 36) {
                
                // Left Column: Square CPU Gauge Simulator
                VStack(spacing: 12) {
                    Text("CPU USAGE")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(status == .error ? .red : .gray)
                    
                    ZStack {
                        // Background track
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 8)
                            .frame(width: 50, height: 50)
                            
                        // Progress track
                        Circle()
                            .trim(from: 0, to: cpuUsage / 100.0)
                            .stroke(status == .error ? Color.red : (cpuUsage > 80 ? Color.orange : Color.accentColor), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 50, height: 50)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.1), value: cpuUsage)
                            
                        Text("\(Int(min(100, cpuUsage)))%")
                            .font(.caption.monospacedDigit().bold())
                            .foregroundColor(status == .error ? .red : .white)
                    }
                }
                .frame(width: 90, height: 90)
                .padding(12)
                .background(Color(white: 0.15))
                .cornerRadius(16)
                .shadow(color: status == .error ? Color.red.opacity(0.4) : .clear, radius: 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(status == .error ? Color.red : Color.white.opacity(0.1), lineWidth: status == .error ? 2 : 1)
                )

                // Right Column: The Loop Visualizer
                ZStack {
                    // The track
                    Circle()
                        .stroke(
                            status == .error ? Color.red.opacity(0.3) : Color.accentColor.opacity(0.2),
                            lineWidth: 6
                        )
                        .frame(width: 110, height: 110)
                    
                    if status == .error {
                       // When broken - Native error symbol instead of flame
                       Image(systemName: "infinity.circle.fill")
                           .font(.largeTitle)
                           .scaleEffect(1.6)
                           .foregroundColor(.orange)
                           .shadow(color: .red.opacity(0.6), radius: 10)
                    } else {
                       Image(systemName: "infinity")
                           .font(.largeTitle)
                           .scaleEffect(1.6)
                           .fontWeight(.light)
                           .foregroundColor(.orange)
                    }
                    
                    // The spinning execution pointer
                    if status != .error {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 14, height: 14)
                            .shadow(color: .white, radius: 6)
                            .offset(y: -55)
                            .rotationEffect(.degrees(rotationAngle))
                    }
                }
                .offset(x: shakeOffset)
            }
            // Below both visualizers
            Text("Loops: \(loopCount)")
                .font(.headline.monospacedDigit())
                .foregroundColor(status == .error ? .red : .primary)
        }
    }
}

@MainActor
extension InfiniteLoopSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        rotationAngle = 0
        loopCount = 0
        cpuUsage = 2.0
        shakeOffset = 0
        flash = false
        outputLines = []
        
        simulationTask = Task { @MainActor in
            var timerTick = 0
            let maxTicks = 26
            
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 150_000_000)
                if Task.isCancelled { break }
                
                timerTick += 1
                
                if timerTick == 1 {
                    currentLine = 1; cpuUsage = 3.0
                    withAnimation { outputLines.append(("fuel = 10", false)) }
                } else if timerTick == 2 {
                    currentLine = 2; cpuUsage = 4.0
                    withAnimation { outputLines.append(("while fuel > 0  → true (fuel never changes!)", false)) }
                } else if timerTick == 3 {
                    currentLine = 3
                    status = .spinning
                    cpuUsage = 5.0
                }
                else if timerTick > 3 {
                    let tickOffset = Double(timerTick - 3)
                    let jump = Int(pow(tickOffset, 2.8) * 4)
                    loopCount += jump + 1
                    currentLine = (timerTick % 2 == 0) ? 2 : 3
                    if timerTick % 5 == 0 {
                        withAnimation { outputLines.append(("Flying  [loop \(loopCount)]", false)) }
                    }
                    
                    // CPU grows from 5% to 100%
                    let progress = tickOffset / Double(maxTicks - 3)
                    cpuUsage = 5.0 + (progress * progress * 95.0)
                    
                    // Spin faster
                    let speedMultiplier = tickOffset * 0.5
                    withAnimation(.linear(duration: 0.15)) {
                        rotationAngle += 45 + (30 * speedMultiplier)
                    }
                    
                    if timerTick > maxTicks {
                        if isFixed {
                            status = .idle
                            withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                            return
                        }
                        status = .error
                        cpuUsage = 100.0
                        flash = true
                        withAnimation { outputLines.append(("Process killed: CPU 100% — loop never terminated", true)) }
                        triggerShake()

                        try? await Task.sleep(nanoseconds: 300_000_000)
                        if !Task.isCancelled { flash = false }
                        break
                    }
                }
            }
        }
    }
    
    func triggerShake() {
        Task { @MainActor in
            let shakes = 15
            let amplitude: CGFloat = 12
            for i in 0..<shakes {
                if Task.isCancelled { break }
                shakeOffset = (i % 2 == 0) ? -amplitude : amplitude
                try? await Task.sleep(nanoseconds: 40_000_000)
            }
            shakeOffset = 0
        }
    }
    
    func restart(isFixed: Bool = false) {
        // Cancel any ongoing simulation and reset state before restarting
        simulationTask?.cancel()
        hasStarted = false
        status = .idle
        currentLine = -1
        rotationAngle = 0
        loopCount = 0
        cpuUsage = 2.0
        shakeOffset = 0
        flash = false
        // Start again
        startExecution(isFixed: isFixed)
    }
}
