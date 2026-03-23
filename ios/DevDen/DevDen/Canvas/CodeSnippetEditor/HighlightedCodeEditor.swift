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
        private var debounceTask: Task<Void, Never>?
        private var highlightTask: Task<Void, Never>?
        private let fontSize: CGFloat
        private let gutterWidth: CGFloat

        init(fontSize: CGFloat, gutterWidth: CGFloat) {
            self.fontSize = fontSize
            self.gutterWidth = gutterWidth
        }

        func detectLanguage(from text: String) -> String? {
            if text.contains("import SwiftUI") { return "swift" }
            if text.contains("fun ") || text.contains("val ") { return "kotlin" }
            if text.contains("def ") { return "python" }
            if text.contains("#include") { return "cpp" }
            if text.contains("function ") || text.contains("=>") { return "javascript" }
            if text.contains("<html") { return "xml" }
            return nil
        }

        func scheduleHighlight(text: String, container: CodeEditorContainerView) {
            debounceTask?.cancel()
            highlightTask?.cancel()

            guard text.count < 20000 else { return }

            // Nothing meaningful to highlight
            let core = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !core.isEmpty else {
                container.gutterView.update(for: container.textView)
                return
            }

            debounceTask = Task { [weak self, weak container] in
                do {
                    try await Task.sleep(nanoseconds: 120_000_000) // ~120ms
                } catch {
                    return // aborted early due to new keystroke
                }

                guard let self, let container else { return }
                guard !Task.isCancelled else { return }

                self.highlightTask = Task { [weak self, weak container] in
                    guard let self, let container else { return }

                    do {
                        let lang = self.detectLanguage(from: text)
                        let reqMode: HighlightMode = lang != nil ? .languageAlias(lang!) : .automatic

                        //    trailing whitespace/newlines are re-appended manually below
                        let result = try await self.highlight.request(
                            core,
                            mode: reqMode,
                            colors: .dark(.atomOne)
                        )

                        guard !Task.isCancelled else { return }
                        
                        // Hop back to MainActor to update the UITextView safely
                        await MainActor.run {
                            guard container.textView.text == text else { return }

                            let mutable = NSMutableAttributedString(result.attributedText)
                            
                            // We need to append back any trailing whitespaces/newlines stripped from `core`
                            let trailingSuffix = text.suffix(text.count - mutable.string.count)
                            if !trailingSuffix.isEmpty {
                                mutable.append(NSAttributedString(
                                    string: String(trailingSuffix),
                                    attributes: container.defaultTypingAttributes
                                ))
                            }
                            mutable.addAttribute(
                                .font,
                                value: UIFont.monospacedSystemFont(ofSize: self.fontSize, weight: .regular),
                                range: NSRange(location: 0, length: mutable.length)
                            )

                            let textView = container.textView
                            let savedRange = textView.selectedRange

                            // beginEditing/endEditing suppresses the flicker flash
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
                            container.highlightCurrentLine()
                        }
                    } catch {
                        // Plain text remains visible — silent fail
                    }
                }
            }
        }
    }
}

// MARK: - Container View

final class DashedSeparatorView: UIView {
    var isVertical: Bool = true
    var dashColor: UIColor = .white.withAlphaComponent(0.15)
    
    private let shapeLayer = CAShapeLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.addSublayer(shapeLayer)
        isUserInteractionEnabled = false
    }
    required init?(coder: NSCoder) { fatalError() }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        shapeLayer.strokeColor = dashColor.cgColor
        shapeLayer.lineDashPattern = [4, 4]
        shapeLayer.lineWidth = 1
        shapeLayer.fillColor = nil
        
        let path = UIBezierPath()
        if isVertical {
            path.move(to: CGPoint(x: bounds.midX, y: 0))
            path.addLine(to: CGPoint(x: bounds.midX, y: bounds.height))
        } else {
            path.move(to: CGPoint(x: 0, y: bounds.midY))
            path.addLine(to: CGPoint(x: bounds.width, y: bounds.midY))
        }
        shapeLayer.path = path.cgPath
    }
}

protocol _CodeEditorDelegate: AnyObject {
    func scheduleHighlight(text: String, container: CodeEditorContainerView)
}

final class CodeEditorContainerView: UIView, UITextViewDelegate, UIScrollViewDelegate {

    // Called on every user edit — hooked up by the representable
    var onCodeChange: ((String) -> Void)?

    let gutterView: LineNumberGutterView
    let scrollView: UIScrollView
    let textView: UITextView
    
    let placeholderLabel: UILabel
    let topSeparator: DashedSeparatorView
    let verticalSeparator: DashedSeparatorView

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
        
        topSeparator = DashedSeparatorView()
        topSeparator.isVertical = false
        verticalSeparator = DashedSeparatorView()
        verticalSeparator.isVertical = true
        
        placeholderLabel = UILabel()
        placeholderLabel.text = "Paste or write your code here"
        placeholderLabel.textColor = UIColor.white.withAlphaComponent(0.3)
        placeholderLabel.font = .monospacedSystemFont(ofSize: fontSize, weight: .regular)
        placeholderLabel.isUserInteractionEnabled = false

        scrollView = UIScrollView()
        scrollView.backgroundColor = .clear
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive

        textView = UITextView()
        textView.tintColor = .systemOrange // cursor color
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
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 12, right: 22)

        super.init(frame: .zero)

        textView.typingAttributes = defaultTypingAttributes
        textView.delegate = self
        scrollView.delegate = self

        scrollView.addSubview(textView)
        scrollView.addSubview(placeholderLabel)
        
        addSubview(scrollView)
        addSubview(gutterView) // on top so it occludes scroll content behind it
        addSubview(topSeparator)
        addSubview(verticalSeparator)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Gutter: fixed strip on the left, always full height
        gutterView.frame = CGRect(x: 0, y: 0, width: gutterWidth, height: bounds.height)
        
        // Separators
        topSeparator.frame = CGRect(x: 0, y: 0, width: bounds.width, height: 1)
        verticalSeparator.frame = CGRect(x: gutterWidth, y: 0, width: 1, height: bounds.height)
        
        // ScrollView: shift to right to prevent text overlap and inset resetting bugs (account for separator width)
        scrollView.frame = CGRect(x: gutterWidth + 1, y: 0, width: bounds.width - gutterWidth - 1, height: bounds.height)
        scrollView.contentInset = .zero
        
        let textInset = textView.textContainerInset
        let fitWidth = max(scrollView.bounds.width, 1)
        let placeholderSize = placeholderLabel.sizeThatFits(CGSize(width: fitWidth - textInset.left - textInset.right, height: .greatestFiniteMagnitude))
        placeholderLabel.frame = CGRect(
            x: textInset.left + 5,
            y: textInset.top,
            width: placeholderSize.width,
            height: placeholderSize.height
        )
        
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
        
        // explicitly size and position textView inside scrollView without AutoLayout
        textView.frame = CGRect(x: 0, y: 0, width: fitWidth, height: max(size.height, scrollView.bounds.height))
        scrollView.contentSize = textView.frame.size
        
        gutterView.contentHeight = size.height
        placeholderLabel.isHidden = !textView.text.isEmpty
    }

    // MARK: UITextViewDelegate

    func textViewDidChange(_ textView: UITextView) {
        textView.typingAttributes = defaultTypingAttributes

        refreshContentSize()
        gutterView.update(for: textView)

        let text = textView.text ?? ""
        onCodeChange?(text)
        coordinator?.scheduleHighlight(text: text, container: self)
        
        highlightCurrentLine()
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        highlightCurrentLine()
    }

    func highlightCurrentLine() {
        guard let textRange = textView.selectedTextRange else { return }

        let cursor = textView.offset(from: textView.beginningOfDocument, to: textRange.start)
        let nsText = textView.text as NSString

        let lineRange = nsText.lineRange(for: NSRange(location: cursor, length: 0))

        let layoutManager = textView.layoutManager
        let textContainer = textView.textContainer

        let glyphRange = layoutManager.glyphRange(forCharacterRange: lineRange, actualCharacterRange: nil)
        let rect = layoutManager.boundingRect(forGlyphRange: glyphRange, in: textContainer)
        
//        if rect.height == 0 {
//            rect.height = UIFont.monospacedSystemFont(ofSize: fontSize, weight: .regular).lineHeight
//        }

        let highlightViewTag = 999

        scrollView.viewWithTag(highlightViewTag)?.removeFromSuperview()

        let highlightView = UIView(frame: CGRect(
            x: 0,
            y: rect.origin.y + textView.textContainerInset.top,
            width: scrollView.bounds.width,
            height: rect.height
        ))

        highlightView.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.1)
        highlightView.tag = highlightViewTag

        scrollView.insertSubview(highlightView, belowSubview: textView)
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
                origins.append(origins.isEmpty ? topInset : origins.last! + font.lineHeight)
            }
            charIndex = NSMaxRange(lineRange)
        }

        // Trailing newline = one extra blank line shown
        if text.hasSuffix("\n") || text.isEmpty {
            origins.append(origins.isEmpty ? topInset : origins.last! + font.lineHeight)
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
