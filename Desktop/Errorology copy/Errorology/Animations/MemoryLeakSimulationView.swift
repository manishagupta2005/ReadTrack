import SwiftUI

struct MemoryLeakSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case allocating
        case error
    }
    
    let executionSpeed: Double = 0.4
    
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var simulationTask: Task<Void, Never>?
    @State private var memoryBlocks: [UUID] = []
    @State private var memoryPercentage: Double = 0.0
    @State private var outputLines: [(text: String, isError: Bool)] = []

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "class ", color: VSColor.keyword), CodeToken(text: "DataLoader", color: VSColor.type), CodeToken(text: " {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "var ", color: VSColor.keyword), CodeToken(text: "cache", color: VSColor.variable), CodeToken(text: ": [", color: VSColor.punct), CodeToken(text: "Data", color: VSColor.type), CodeToken(text: "] = []", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "func ", color: VSColor.keyword), CodeToken(text: "load", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "    ", color: VSColor.plain), CodeToken(text: "while ", color: VSColor.keyword), CodeToken(text: "true ", color: VSColor.keyword), CodeToken(text: "{", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "      ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "data", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "Data", color: VSColor.type), CodeToken(text: "(count: 1_048_576)", color: VSColor.number)]),
            CodeLine([CodeToken(text: "      ", color: VSColor.plain), CodeToken(text: "cache", color: VSColor.variable), CodeToken(text: ".append(", color: VSColor.punct), CodeToken(text: "data", color: VSColor.variable), CodeToken(text: ")", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "    ", color: VSColor.plain), CodeToken(text: "}", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "}", color: VSColor.punct)]),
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

extension MemoryLeakSimulationView {
    var animationView: some View {
        HStack(spacing: 24) {
            
            // Left Column: RAM Bar
            VStack(spacing: 8) {
                Text("RAM USAGE")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(status == .error ? .red : .gray)
                
                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        // Background track
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.1))
                        
                        // Fill bar
                        RoundedRectangle(cornerRadius: 6)
                            .fill(status == .error ? Color.red : (memoryPercentage > 80 ? Color.orange : Color.accentColor))
                            .frame(height: geo.size.height * (memoryPercentage / 100.0))
                            .animation(.linear(duration: executionSpeed), value: memoryPercentage)
                    }
                }
                .frame(width: 32, height: 120)
                
                Text("\(Int(min(100, memoryPercentage)))%")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundColor(status == .error ? .red : .white)
            }
            .padding(14)
            .background(Color(white: 0.15))
            .cornerRadius(12)
            .shadow(color: status == .error ? Color.red.opacity(0.4) : .clear, radius: 10)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(status == .error ? Color.red : Color.white.opacity(0.1), lineWidth: status == .error ? 2 : 1)
            )

            // Right Column: Object Heap
            VStack(alignment: .leading, spacing: 10) {
                Text("Heap Space `cache`")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gray)
                
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [4]))
                        .frame(width: 160, height: 120)
                        .foregroundColor(status == .error ? .red : .accentColor.opacity(0.5))
                    
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 30))], spacing: 6) {
                            ForEach(memoryBlocks, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(status == .error ? Color.red.opacity(0.6) : Color.accentColor.opacity(0.7))
                                    .frame(height: 20)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .padding(8)
                    }
                    .frame(width: 160, height: 120)
                }
                .overlay(
                    Group {
                        if status == .error {
                            Image(systemName: "memorychip.fill")
                                .font(.largeTitle)
                                .scaleEffect(1.8)
                                .foregroundColor(.orange)
                                .shadow(color: .red.opacity(0.6), radius: 10)
                        }
                    }
                )
            }
            .offset(x: shakeOffset)
        }
    }
}

@MainActor
extension MemoryLeakSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        memoryBlocks.removeAll()
        memoryPercentage = 5.0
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
                    withAnimation { outputLines.append(("cache = [] (empty, ready to grow)", false)) }
                } else if timerTick == 2 {
                    currentLine = 2
                    withAnimation { outputLines.append(("load() called", false)) }
                } else if timerTick == 3 {
                    currentLine = 3
                } else if timerTick > 3 {
                    let loopTick = (timerTick - 3) % 4

                    if loopTick == 1 {
                        currentLine = 4
                    } else if loopTick == 2 {
                        currentLine = 5
                        status = .allocating
                        memoryPercentage = min(100.0, memoryPercentage + 12.0)
                        withAnimation {
                            for _ in 0..<3 { memoryBlocks.append(UUID()) }
                        }
                        let mb = Int(memoryPercentage / 100.0 * 512)
                        withAnimation { outputLines.append(("cache.append(data)  [RAM: \(mb) MB used]", false)) }
                        if memoryPercentage >= 100 {
                            if isFixed {
                                status = .idle
                                withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                                return
                            }
                            status = .error
                            flash = true
                            withAnimation { outputLines.append(("Fatal error: Out of memory — process terminated", true)) }
                            triggerShake()
                            try? await Task.sleep(nanoseconds: 300_000_000)
                            if !Task.isCancelled { flash = false }
                            break
                        }
                    } else if loopTick == 3 {
                        currentLine = 6
                    } else if loopTick == 0 {
                        currentLine = 3
                    }
                }
            }
        }
    }

    func triggerShake() {
        Task { @MainActor in
            let shakes = 12
            let amplitude: CGFloat = 10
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
