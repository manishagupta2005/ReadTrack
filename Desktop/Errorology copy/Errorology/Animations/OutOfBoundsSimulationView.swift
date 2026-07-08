import SwiftUI

struct OutOfBoundsSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case iterating
        case error
    }
    
    let executionSpeed: Double = 0.8
    let arraySize = 3
    
    @State private var status: AppStatus = .idle
    @State private var currentLine: Int = -1
    @State private var showExplanationSheet = false
    @State private var flash = false
    @State private var currentIndex: Int = -1
    @State private var shakeOffset: CGFloat = 0
    @State private var hasStarted = false
    @State private var outputLines: [(text: String, isError: Bool)] = []
    @State private var simulationTask: Task<Void, Never>?

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "func", color: VSColor.keyword), CodeToken(text: " printItems", color: VSColor.method), CodeToken(text: "() {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "let ", color: VSColor.keyword), CodeToken(text: "nums", color: VSColor.variable), CodeToken(text: " = ", color: VSColor.punct), CodeToken(text: "[10, 20, 30]", color: VSColor.number)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "for ", color: VSColor.keyword), CodeToken(text: "i", color: VSColor.variable), CodeToken(text: " in ", color: VSColor.keyword), CodeToken(text: "0", color: VSColor.number), CodeToken(text: "...", color: VSColor.punct), CodeToken(text: "\(arraySize)", color: VSColor.number), CodeToken(text: " {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "    ", color: VSColor.plain), CodeToken(text: "print", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "nums", color: VSColor.variable), CodeToken(text: "[i]", color: VSColor.punct), CodeToken(text: ")", color: VSColor.punct)]),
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

extension OutOfBoundsSimulationView {
    var animationView: some View {
        VStack(spacing: 20) {
            
            // Pointer displaying current i value
            if currentIndex >= 0 {
                HStack(spacing: 0) {
                    ForEach(0...arraySize, id: \.self) { index in
                        VStack {
                            Image(systemName: "arrow.down")
                                .font(.title2)
                                .foregroundColor(.orange)
                                .opacity(currentIndex == index ? 1 : 0)
                                .offset(y: (currentIndex == index && index == arraySize && status == .error) ? 10 : 0)
                            
                            Text("i = \(index)")
                                .font(.caption.monospaced())
                                .foregroundColor(currentIndex == index ? .primary : .clear)
                        }
                        .frame(width: 60)
                    }
                }
                .animation(.spring(), value: currentIndex)
            } else {
                Text(" ").frame(height: 50)
            }
            
            // Array Blocks
            HStack(spacing: 0) {
                ForEach(0..<arraySize, id: \.self) { index in
                    ZStack {
                        Rectangle()
                            .stroke(Color.gray, lineWidth: 2)
                            .background(Color.accentColor.opacity(0.2))
                            .frame(width: 60, height: 60)
                        
                        Text("\( (index + 1) * 10 )")
                            .font(.headline)
                        
                        // Index label
                        Text("\(index)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                            .offset(y: -40)
                    }
                }
                
                // Out of Bounds Area
                ZStack {
                    Rectangle()
                        .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5]))
                        .frame(width: 60, height: 60)
                        .foregroundColor(status == .error ? .red : .gray.opacity(0.5))
                        .overlay(
                            Text("?")
                                .foregroundColor(status == .error ? .red : .gray)
                        )
                    
                    Text("\(arraySize)")
                        .font(.caption2)
                        .foregroundColor(status == .error ? .red : .gray)
                        .offset(y: -40)
                    
                    if status == .error {
                        Image(systemName: "rectangle.stack.badge.minus")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                    }
                }
                .offset(x: shakeOffset)
            }
            .padding(.horizontal)
        }
    }
}

@MainActor
extension OutOfBoundsSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        currentIndex = -1
        shakeOffset = 0
        flash = false
        outputLines = []
        let numsOutput = [10, 20, 30]

        simulationTask = Task { @MainActor in
            var iteration = 0
            while !Task.isCancelled && iteration <= arraySize {
                status = .iterating
                currentLine = 2

                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 0.4 * 1_000_000_000))
                if Task.isCancelled { break }

                if iteration < arraySize {
                    currentIndex = iteration
                    currentLine = 3
                    withAnimation { outputLines.append(("nums[\(iteration)] = \(numsOutput[iteration])", false)) }
                } else {
                    currentIndex = iteration
                    currentLine = 3

                    try? await Task.sleep(nanoseconds: 200_000_000)
                    if Task.isCancelled { break }

                    if isFixed {
                        status = .idle
                        currentLine = 4
                        withAnimation { outputLines.append(("Loop finished successfully.", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("Fatal error: Index \(iteration) out of range", true)) }
                    triggerShake()

                    try? await Task.sleep(nanoseconds: 300_000_000)
                    if !Task.isCancelled { flash = false }
                }

                iteration += 1
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 0.6 * 1_000_000_000))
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

