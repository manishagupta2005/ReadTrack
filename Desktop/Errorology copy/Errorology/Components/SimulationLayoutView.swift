import SwiftUI

struct AnimationCompleteKey: EnvironmentKey {
    static let defaultValue: (() -> Void)? = nil
}

extension EnvironmentValues {
    var onAnimationComplete: (() -> Void)? {
        get { self[AnimationCompleteKey.self] }
        set { self[AnimationCompleteKey.self] = newValue }
    }
}

struct SimulationLayoutView<Content: View>: View {
    let codeLines: [CodeLine]
    let currentLine: Int
    let hasError: Bool
    let hasStarted: Bool
    var outputLines: [(text: String, isError: Bool)] = []
    var language: String = "swift"

    let runAction: (Bool) -> Void
    let replayAction: (Bool) -> Void
    @ViewBuilder let animationContent: Content

    @State private var linesVisible: [Bool] = []
    @State private var blockAppeared = false
    @State private var errorPulse = false
    @State private var buttonScale: CGFloat = 1.0

    init(
        codeLines: [CodeLine],
        currentLine: Int,
        hasError: Bool,
        hasStarted: Bool,
        outputLines: [(text: String, isError: Bool)] = [],
        language: String = "swift",
        runAction: @escaping (Bool) -> Void,
        replayAction: @escaping (Bool) -> Void,
        @ViewBuilder animationContent: () -> Content
    ) {
        self.codeLines = codeLines
        self.currentLine = currentLine
        self.hasError = hasError
        self.hasStarted = hasStarted
        self.outputLines = outputLines
        self.language = language
        self.runAction = runAction
        self.replayAction = replayAction
        self.animationContent = animationContent()
    }

    @Environment(\.onAnimationComplete) var onAnimationComplete

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                
                codeSnippetView
                    .padding(.top, 12)

                // ── Visualization + Output ──
                VStack(spacing: 10) {
                    Text("Visualization")
                        .font(.caption.bold())
                        .tracking(2.0)
                        .foregroundStyle(.secondary)

                    VStack {
                        animationContent
                    }
                    .padding(16)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(white: 0.13))
                            if hasError {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.red.opacity(errorPulse ? 0.15 : 0.05))
                                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: errorPulse)
                            }
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(hasError ? Color.red.opacity(0.6) : Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.3), radius: 10, y: 5)

                    // ── Output Console ──
                    if !outputLines.isEmpty {
                        outputConsole
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                actionButtonsView
                    .padding(.top, 8)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .background(
            PremiumBackground()
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
        )
        .onAppear {
            triggerEntrance()
        }
        .onChange(of: hasError) {
            if hasError {
                triggerErrorPulse()
                // Delay the alert so the user can see the error output first
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    onAnimationComplete?()
                }
            }
        }
        .onChange(of: hasStarted) { if hasStarted { buttonScale = 1.0 } }
    }

    // MARK: – Output Console

    private var outputConsole: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "terminal")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text("Output")
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(white: 0.16))

            // Lines
            VStack(alignment: .leading, spacing: 2) {
                ForEach(outputLines.indices, id: \.self) { i in
                    HStack(spacing: 6) {
                        Text(outputLines[i].isError ? "✕" : "›")
                            .font(.caption2.monospaced().bold())
                            .foregroundStyle(outputLines[i].isError ? Color.red : Color.accentColor)
                        Text(outputLines[i].text)
                            .font(.caption2.monospaced())
                            .foregroundStyle(outputLines[i].isError
                                ? Color(red: 1, green: 0.45, blue: 0.40)
                                : Color(red: 0.60, green: 0.85, blue: 0.60))
                    }
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: outputLines.count)
        }
        .background(Color(white: 0.11))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(hasError ? Color.red.opacity(0.4) : Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    // MARK: – Code Snippet

    private var codeSnippetView: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Editor top bar
            HStack(spacing: 8) {
                Circle().fill(Color(red: 1, green: 0.37, blue: 0.34)).frame(width: 8, height: 8)
                Circle().fill(Color(red: 0.99, green: 0.73, blue: 0.23)).frame(width: 8, height: 8)
                Circle().fill(Color(red: 0.20, green: 0.78, blue: 0.35)).frame(width: 8, height: 8)
                Spacer()
                Text("main.swift")
                    .font(.caption2.monospaced())
                    .foregroundStyle(Color.white.opacity(0.35))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Color(white: 0.16))

            // Code lines
            VStack(alignment: .leading, spacing: 0) {
                ForEach(codeLines.indices, id: \.self) { index in
                    lineRow(for: index)
                        .opacity(lineOpacity(index))
                        .offset(y: lineOffset(index))
                        .animation(
                            .spring(response: 0.5, dampingFraction: 0.75).delay(Double(index) * 0.09),
                            value: blockAppeared
                        )
                }
            }
            .padding(.vertical, 10)

            // Execution status strip
            executionStatusStrip
        }
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(white: 0.11))
                if hasError {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.red.opacity(errorPulse ? 0.18 : 0.06))
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: errorPulse)
                }
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    hasError ? Color.red.opacity(0.7) : Color.white.opacity(0.1),
                    lineWidth: hasError ? 1.5 : 1
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(
            color: hasError ? Color.red.opacity(0.25) : Color.black.opacity(0.3),
            radius: hasError ? 16 : 8, y: 4
        )
        .padding(.horizontal, 20)
    }

    // MARK: – Execution Status Strip

    @ViewBuilder
    private var executionStatusStrip: some View {
        if hasStarted {
            HStack(spacing: 6) {
                if hasError {
                    Image(systemName: "xmark.circle.fill").font(.caption2).foregroundStyle(.red)
                    Text(currentLine >= 0 ? "Error on line \(currentLine + 1)" : "Error")
                        .font(.caption2.monospaced()).foregroundStyle(.red)
                } else if currentLine >= 0 {
                    Image(systemName: "arrow.right.circle.fill").font(.caption2).foregroundStyle(Color.accentColor)
                    Text("Executing line \(currentLine + 1)...")
                        .font(.caption2.monospaced()).foregroundStyle(Color.accentColor)
                } else {
                    Image(systemName: "clock").font(.caption2).foregroundStyle(.secondary)
                    Text("Ready").font(.caption2.monospaced()).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background((hasError ? Color.red : Color.accentColor).opacity(0.08))
            .animation(.easeInOut(duration: 0.25), value: currentLine)
            .animation(.easeInOut(duration: 0.25), value: hasError)
        }
    }

    // MARK: – Line Row

    @ViewBuilder
    private func lineRow(for index: Int) -> some View {
        HStack(alignment: .top, spacing: 0) {
            Text("\(index + 1)")
                .font(.caption2.monospaced())
                .foregroundStyle(currentLine == index
                    ? (hasError ? Color.red.opacity(0.9) : Color.accentColor.opacity(0.9))
                    : Color.white.opacity(0.2))
                .frame(width: 28, alignment: .trailing)
                .padding(.trailing, 10)

            Rectangle()
                .fill(currentLine == index
                    ? (hasError ? Color.red : Color.accentColor)
                    : Color.clear)
                .frame(width: 2)
                .padding(.trailing, 8)

            let attributedString: AttributedString = {
                var result = AttributedString("")
                for token in codeLines[index].tokens {
                    var attrToken = AttributedString(token.text)
                    attrToken.font = .footnote.monospaced()
                    attrToken.foregroundColor = token.color
                    result.append(attrToken)
                }
                return result
            }()

            Text(attributedString).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 3)
        .background(
            currentLine == index
                ? (hasError ? Color.red.opacity(0.12) : Color.white.opacity(0.06))
                : Color.clear
        )
        .scaleEffect(currentLine == index && hasError ? 1.01 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: currentLine)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: hasError)
    }

    // MARK: – Action Button

    private var actionButtonsView: some View {
        Button(action: { hasStarted ? replayAction(false) : runAction(false) }) {
            Image(systemName: hasStarted ? "arrow.clockwise" : "play.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(hasStarted ? Color.accentColor : Color.white)
                .padding(18)
                .background(
                    Circle()
                        .fill(hasStarted ? Color.accentColor.opacity(0.15) : Color.accentColor)
                        .shadow(color: hasStarted ? .clear : Color.accentColor.opacity(0.45), radius: 10, y: 5)
                )
        }
        .scaleEffect(buttonScale)
        .animation(.easeInOut(duration: 0.2), value: hasStarted)
        .onAppear { startButtonBreathe() }
        .padding(.vertical, 20)
    }
    private func lineOpacity(_ index: Int) -> Double {
        guard index < linesVisible.count else { return 0 }
        return linesVisible[index] ? 1 : 0
    }

    private func lineOffset(_ index: Int) -> CGFloat {
        guard index < linesVisible.count else { return 12 }
        return linesVisible[index] ? 0 : 12
    }

    private func triggerEntrance() {
        linesVisible = Array(repeating: false, count: codeLines.count)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            blockAppeared = true
            for i in codeLines.indices {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.09) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                        if i < linesVisible.count { linesVisible[i] = true }
                    }
                }
            }
        }
    }

    private func triggerErrorPulse() { errorPulse = true }

    private func startButtonBreathe() {
        guard !hasStarted else { return }
        withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
            buttonScale = 1.07
        }
    }
}
