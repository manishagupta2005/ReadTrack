import SwiftUI

struct ThreadDeadlockSimulationView: View {
    
    enum AppStatus {
        case idle
        case running
        case locking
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
    @State private var thread1HasLockA = false
    @State private var thread1WantsLockB = false
    @State private var thread2HasLockB = false
    @State private var thread2WantsLockA = false

    var codeLines: [CodeLine] {
        [
            CodeLine([CodeToken(text: "synchronized", color: VSColor.keyword), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "lockA", color: VSColor.variable), CodeToken(text: ") {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "Thread", color: VSColor.type), CodeToken(text: ".", color: VSColor.punct), CodeToken(text: "sleep", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "100", color: VSColor.number), CodeToken(text: ");", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "synchronized", color: VSColor.keyword), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "lockB", color: VSColor.variable), CodeToken(text: ") { ... }", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "}", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "synchronized", color: VSColor.keyword), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "lockB", color: VSColor.variable), CodeToken(text: ") {", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "Thread", color: VSColor.type), CodeToken(text: ".", color: VSColor.punct), CodeToken(text: "sleep", color: VSColor.method), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "100", color: VSColor.number), CodeToken(text: ");", color: VSColor.punct)]),
            CodeLine([CodeToken(text: "  ", color: VSColor.plain), CodeToken(text: "synchronized", color: VSColor.keyword), CodeToken(text: "(", color: VSColor.punct), CodeToken(text: "lockA", color: VSColor.variable), CodeToken(text: ") { ... }", color: VSColor.punct)]),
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

extension ThreadDeadlockSimulationView {
    private var interactionVisual: some View {
        ZStack {
            if status == .error {
                Image(systemName: "lock.shield.fill")
                    .font(.largeTitle.bold())
                    .scaleEffect(1.4)
                    .foregroundColor(.orange)
                    .rotationEffect(.degrees(45))

                Image(systemName: "lock.fill")
                    .font(.largeTitle.weight(.black))
                    .scaleEffect(1.2)
                    .foregroundColor(.orange)
                    .shadow(color: .red, radius: 10)
            } else if status == .locking {
                Image(systemName: "arrow.left.and.right")
                    .font(.title.bold())
                    .foregroundColor(.orange)
            } else {
                Image(systemName: "arrow.left.and.right")
                    .font(.title.bold())
                    .foregroundColor(.orange)
            }
        }
    }
    
    var animationView: some View {
        HStack(spacing: 24) {
            
            // Thread 1
            VStack(spacing: 12) {
                Text("Thread 1")
                    .font(.caption.weight(.bold))
                    .foregroundColor(status == .error ? .red : .blue)
                
                ZStack {
                    Circle()
                        .stroke(status == .error ? Color.red : Color.blue, lineWidth: 4)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "lock.rotation")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: thread1HasLockA ? "lock.fill" : "lock.open")
                            .foregroundColor(.orange)
                        Text("Lock A")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    HStack {
                        Image(systemName: thread1WantsLockB ? "clock.fill" : "lock.open")
                            .foregroundColor(.orange)
                        Text("Lock B")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            .offset(x: shakeOffset)
            
            // Interaction visual (Deadlock icon)
            interactionVisual
            
            // Thread 2
            VStack(spacing: 12) {
                Text("Thread 2")
                    .font(.caption.weight(.bold))
                    .foregroundColor(status == .error ? .red : .purple)
                
                ZStack {
                    Circle()
                        .stroke(status == .error ? Color.red : Color.purple, lineWidth: 4)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "lock.rotation")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: thread2HasLockB ? "lock.fill" : "lock.open")
                            .foregroundColor(.orange)
                        Text("Lock B")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    HStack {
                        Image(systemName: thread2WantsLockA ? "clock.fill" : "lock.open")
                            .foregroundColor(.orange)
                        Text("Lock A")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            .offset(x: -shakeOffset) // shake opposite direction
            
        }
        .padding(16)
    }
}

@MainActor
extension ThreadDeadlockSimulationView {
    func startExecution(isFixed: Bool = false) {
        simulationTask?.cancel()
        hasStarted = true
        status = .running
        currentLine = 0
        flash = false
        shakeOffset = 0
        outputLines = []
        thread1HasLockA = false
        thread1WantsLockB = false
        thread2HasLockB = false
        thread2WantsLockA = false

        simulationTask = Task { @MainActor in
            var timerTick = 0
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(executionSpeed * 1_000_000_000))
                if Task.isCancelled { break }

                timerTick += 1

                if timerTick == 1 {
                    currentLine = 0
                    withAnimation { thread1HasLockA = true }
                    withAnimation { outputLines.append(("Thread 1 acquired Lock A", false)) }
                } else if timerTick == 2 {
                    currentLine = 4
                    withAnimation { thread2HasLockB = true }
                    withAnimation { outputLines.append(("Thread 2 acquired Lock B", false)) }
                } else if timerTick == 3 {
                    currentLine = 2
                    status = .locking
                    withAnimation { thread1WantsLockB = true }
                    withAnimation { outputLines.append(("Thread 1 waiting for Lock B  ⏳", false)) }
                } else if timerTick == 4 {
                    currentLine = 6
                    withAnimation { thread2WantsLockA = true }
                    withAnimation { outputLines.append(("Thread 2 waiting for Lock A  ⏳", false)) }
                } else if timerTick == 6 {
                    if isFixed {
                        status = .idle
                        withAnimation { outputLines.append(("Success: Execution completed without errors", false)) }
                        return
                    }
                    status = .error
                    flash = true
                    withAnimation { outputLines.append(("Deadlock: both threads waiting forever", true)) }
                    triggerShake()
                    currentLine = -1
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    if !Task.isCancelled { flash = false }
                    break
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
    }
    
    func restart(isFixed: Bool = false) {
        
        simulationTask?.cancel()
        simulationTask = nil
        startExecution(isFixed: isFixed)
    }
 
    
}
