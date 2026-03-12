//
//  HighlightedCodeEditor.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/03/26.
//

import SwiftUI
import UIKit
import HighlightSwift

// MARK: - Public SwiftUI wrapper

struct HighlightedCodeEditor: View {
    @Binding var code: String

    var body: some View {
        _CodeEditorRepresentable(code: $code)
    }
}

// MARK: - UIViewRepresentable

private struct _CodeEditorRepresentable: UIViewRepresentable {
    @Binding var code: String

    let fontSize: CGFloat = 14
    let gutterWidth: CGFloat = 44

    func makeUIView(context: Context) -> CodeEditorContainerView {
        let container = CodeEditorContainerView(fontSize: fontSize, gutterWidth: gutterWidth)
        container.onCodeChange = { [weak container] newCode in
            // Mark that this change originated from the UITextView to prevent feedback loops
            context.coordinator.externalChangeInFlight = true
            // Update the bound SwiftUI state
            code = newCode
            // Optionally update gutter immediately if container still exists
            container?.gutterView.update(for: container!.textView)
        }
        container.setText(code)
        return container
    }

    func updateUIView(_ container: CodeEditorContainerView, context: Context) {
        guard !context.coordinator.externalChangeInFlight else {
            context.coordinator.externalChangeInFlight = false
            return
        }
        // Programmatic update from outside
        if container.textView.text != code {
            container.setText(code)
            context.coordinator.scheduleHighlight(text: code, container: container)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(fontSize: fontSize, gutterWidth: gutterWidth) }

    // MARK: - Coordinator

    class Coordinator {
        var externalChangeInFlight = false

        private let highlight = Highlight()
        private var highlightTask: Task<Void, Never>?
        private let fontSize: CGFloat
        private let gutterWidth: CGFloat

        init(fontSize: CGFloat, gutterWidth: CGFloat) {
            self.fontSize = fontSize
            self.gutterWidth = gutterWidth
        }

        func scheduleHighlight(text: String, container: CodeEditorContainerView) {
            highlightTask?.cancel()

            // Nothing meaningful to highlight
            let core = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !core.isEmpty else {
                container.gutterView.update(for: container.textView)
                return
            }

            highlightTask = Task { @MainActor [weak self, weak container] in
                guard let self, let container else { return }
                do {
                    // ✅ Only send trimmed content to highlighter —
                    //    trailing whitespace/newlines are re-appended manually below
                    let result = try await highlight.request(core, colors: .dark(.atomOne))

                    guard !Task.isCancelled, container.textView.text == text else { return }

                    let mutable = NSMutableAttributedString(result.attributedText)

                    // ✅ Re-attach trailing whitespace the highlighter stripped
                    let trailingSuffix = text.suffix(text.count - mutable.string.count)
                    if !trailingSuffix.isEmpty {
                        mutable.append(NSAttributedString(
                            string: String(trailingSuffix),
                            attributes: container.defaultTypingAttributes
                        ))
                    }

                    // Enforce monospaced font across the whole string
                    mutable.addAttribute(
                        .font,
                        value: UIFont.monospacedSystemFont(ofSize: fontSize, weight: .regular),
                        range: NSRange(location: 0, length: mutable.length)
                    )

                    let textView = container.textView
                    let savedRange = textView.selectedRange

                    // ✅ beginEditing/endEditing suppresses the flicker flash
                    textView.textStorage.beginEditing()
                    textView.textStorage.setAttributedString(mutable)
                    textView.textStorage.endEditing()

                    // Restore cursor + typing attrs so next keypress inherits correct style
                    textView.typingAttributes = container.defaultTypingAttributes
                    let safeEnd = textView.textStorage.length
                    textView.selectedRange = NSRange(
                        location: min(savedRange.location, safeEnd),
                        length: min(savedRange.length, max(0, safeEnd - savedRange.location))
                    )

                    container.gutterView.update(for: textView)
                } catch {
                    // Plain text remains visible — silent fail
                }
            }
        }
    }
}

// MARK: - Container View

protocol _CodeEditorDelegate: AnyObject {
    func scheduleHighlight(text: String, container: CodeEditorContainerView)
}

final class CodeEditorContainerView: UIView, UITextViewDelegate, UIScrollViewDelegate {

    // Called on every user edit — hooked up by the representable
    var onCodeChange: ((String) -> Void)?

    let gutterView: LineNumberGutterView
    let scrollView: UIScrollView
    let textView: UITextView

    private let gutterWidth: CGFloat
    private let fontSize: CGFloat

    // Reference back to coordinator so container can trigger re-highlight
    fileprivate weak var coordinator: _CodeEditorRepresentable.Coordinator?

    var defaultTypingAttributes: [NSAttributedString.Key: Any] {
        [
            .font: UIFont.monospacedSystemFont(ofSize: fontSize, weight: .regular),
            .foregroundColor: UIColor.white
        ]
    }

    init(fontSize: CGFloat, gutterWidth: CGFloat) {
        self.fontSize = fontSize
        self.gutterWidth = gutterWidth

        gutterView = LineNumberGutterView(fontSize: fontSize, width: gutterWidth)
        gutterView.backgroundColor = .clear
        gutterView.isUserInteractionEnabled = false

        scrollView = UIScrollView()
        scrollView.backgroundColor = .clear
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive

        textView = UITextView()
        textView.isScrollEnabled = false
        textView.backgroundColor = .clear
        textView.textColor = .white
        textView.font = .monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.autocorrectionType = .no
        textView.autocapitalizationType = .none
        textView.spellCheckingType = .no
        textView.smartDashesType = .no
        textView.smartQuotesType = .no
        textView.smartInsertDeleteType = .no
        textView.keyboardAppearance = .dark
        textView.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 12)

        super.init(frame: .zero)

        textView.typingAttributes = defaultTypingAttributes
        textView.delegate = self
        scrollView.delegate = self

        scrollView.addSubview(textView)
        addSubview(scrollView)
        addSubview(gutterView) // on top so it occludes scroll content behind it

        textView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            textView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            textView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Gutter: fixed strip on the left, always full height
        gutterView.frame = CGRect(x: 0, y: 0, width: gutterWidth, height: bounds.height)
        // ScrollView: full bounds; content inset keeps text clear of gutter
        scrollView.frame = bounds
        scrollView.contentInset = UIEdgeInsets(top: 0, left: gutterWidth, bottom: 0, right: 0)
        refreshContentSize()
    }

    func setText(_ text: String) {
        textView.text = text
        textView.typingAttributes = defaultTypingAttributes
        refreshContentSize()
        gutterView.update(for: textView)
    }

    private func refreshContentSize() {
        let fitWidth = max(scrollView.bounds.width, 1)
        let size = textView.sizeThatFits(CGSize(width: fitWidth, height: .greatestFiniteMagnitude))
        textView.frame.size = CGSize(width: fitWidth, height: size.height)
        scrollView.contentSize = CGSize(width: fitWidth, height: size.height)
        gutterView.contentHeight = size.height
    }

    // MARK: UITextViewDelegate

    func textViewDidChange(_ textView: UITextView) {
        // ✅ Always restore typing attributes immediately on change —
        //    this is what makes trailing spaces/newlines stick
        textView.typingAttributes = defaultTypingAttributes

        refreshContentSize()
        gutterView.update(for: textView)

        let text = textView.text ?? ""
        onCodeChange?(text)
        coordinator?.scheduleHighlight(text: text, container: self)
    }

    // MARK: UIScrollViewDelegate — sync gutter vertically with scroll

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        gutterView.frame.origin.y = offsetY
        gutterView.contentOffsetY = offsetY
        gutterView.setNeedsDisplay()
    }
}

// MARK: - Gutter View

final class LineNumberGutterView: UIView {
    var lineOrigins: [CGFloat] = []
    var contentHeight: CGFloat = 0
    var contentOffsetY: CGFloat = 0

    private let fontSize: CGFloat
    private let width: CGFloat

    init(fontSize: CGFloat, width: CGFloat) {
        self.fontSize = fontSize
        self.width = width
        super.init(frame: .zero)
        isOpaque = false
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(for textView: UITextView) {
        let text = textView.text ?? ""
        let font = UIFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        let topInset = textView.textContainerInset.top
        let layoutManager = textView.layoutManager
        let textContainer = textView.textContainer
        let nsText = text as NSString

        var origins: [CGFloat] = []
        var charIndex = 0

        while charIndex < nsText.length {
            let lineRange = nsText.lineRange(for: NSRange(location: charIndex, length: 0))
            let glyphRange = layoutManager.glyphRange(forCharacterRange: lineRange, actualCharacterRange: nil)

            if glyphRange.length > 0 {
                let rect = layoutManager.boundingRect(forGlyphRange: glyphRange, in: textContainer)
                origins.append(rect.origin.y + topInset)
            } else {
                // Empty line — extrapolate from previous
                origins.append((origins.last ?? topInset) + font.lineHeight)
            }
            charIndex = NSMaxRange(lineRange)
        }

        // Trailing newline = one extra blank line shown
        if text.hasSuffix("\n") || text.isEmpty {
            origins.append((origins.last ?? topInset) + font.lineHeight)
        }

        lineOrigins = origins
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.clear(rect)

        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: fontSize - 2, weight: .regular),
            .foregroundColor: UIColor.secondaryLabel
        ]

        let visibleMin = contentOffsetY
        let visibleMax = contentOffsetY + bounds.height

        for (i, originY) in lineOrigins.enumerated() {
            guard originY < visibleMax, originY + fontSize + 4 > visibleMin else { continue }
            let label = "\(i + 1)" as NSString
            let size = label.size(withAttributes: attrs)
            label.draw(
                at: CGPoint(x: bounds.width - size.width - 8, y: originY - contentOffsetY),
                withAttributes: attrs
            )
        }
    }
}
