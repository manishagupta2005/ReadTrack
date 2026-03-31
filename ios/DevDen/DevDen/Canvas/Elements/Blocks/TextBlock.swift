//
//  TextBlock.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI
import UIKit

struct TextBlockView: View {
    @Bindable var block: StructuredBlock
    var isFocused: Bool
    var onFocus: () -> Void
    var onReturn: () -> Void
    var onDelete: () -> Void

    @State private var contentHeight: CGFloat = 36
    @State private var selectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var formattingCommand: FormattingCommand?
    @State private var isTextFocused: Bool = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if String(block.attributedText.characters).isEmpty {
                Text("Type something...")
                    .font(.body)
                    .foregroundStyle(Color(UIColor.placeholderText))
                    .padding(.top, 4)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
                    .opacity(isFocused || isTextFocused ? 0.4 : 1.0)
            }
            
            StructuredTextEditor(
                attributedText: $block.attributedText,
                isFocused: $isTextFocused,
                selectedRange: $selectedRange,
                command: $formattingCommand,
                contentHeight: $contentHeight,
                onReturn: onReturn,
                onDeleteEmpty: onDelete
            )
            .frame(height: max(contentHeight, 36))
        }
        .onAppear {
            if isFocused {
                isTextFocused = true
            }
        }
        .onChange(of: isFocused) { _, newValue in
            if newValue {
                isTextFocused = true
            } else {
                isTextFocused = false
            }
        }
        .onTapGesture {
            onFocus()
            isTextFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .structuredCanvasFormatting)) { note in
            guard isTextFocused, let cmd = note.object as? FormattingCommand else { return }
            formattingCommand = cmd
        }
    }
}

// MARK: - Structured Text Editor (adapted RichTextEditor)

struct StructuredTextEditor: UIViewRepresentable {
    @Binding var attributedText: AttributedString
    @Binding var isFocused: Bool
    @Binding var selectedRange: NSRange
    @Binding var command: FormattingCommand?
    @Binding var contentHeight: CGFloat

    var onReturn: () -> Void
    var onDeleteEmpty: () -> Void

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 0)
        tv.textContainer.lineFragmentPadding = 0
        tv.textContainer.widthTracksTextView = true
        tv.delegate = context.coordinator
        tv.allowsEditingTextAttributes = true
        tv.keyboardDismissMode = .interactive

        let mutable = NSMutableAttributedString(attributedText)
        let fullRange = NSRange(location: 0, length: mutable.length)
        mutable.addAttribute(.foregroundColor, value: UIColor.label, range: fullRange)
        mutable.enumerateAttribute(.font, in: fullRange, options: []) { value, range, _ in
            if value == nil {
                mutable.addAttribute(.font, value: UIFont.preferredFont(forTextStyle: .body), range: range)
            }
        }
        tv.attributedText = mutable
        tv.typingAttributes = [
            .font: UIFont.preferredFont(forTextStyle: .body),
            .foregroundColor: UIColor.label
        ]

        let accessory = UIHostingController(rootView: InputAccessoryBar(
            onBold: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.toggleBold) },
            onItalic: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.toggleItalic) },
            onUnderline: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.toggleUnderline) },
            onAlignLeft: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.alignLeft) },
            onAlignCenter: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.alignCenter) },
            onAlignRight: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.alignRight) },
            onBullets: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.bullets) },
            onNumbered: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.numbered) },
            onIncreaseFontSize: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.increaseFontSize) },
            onDecreaseFontSize: { NotificationCenter.default.post(name: .structuredCanvasFormatting, object: FormattingCommand.decreaseFontSize) },
            onInsertBlock: { NotificationCenter.default.post(name: .showBlockPicker, object: nil) }
        ))
        // Size the accessory to the text view's current width; it will update once attached to a window
        accessory.view.frame = CGRect(x: 0, y: 0, width: tv.bounds.width, height: 50)
        accessory.view.backgroundColor = .clear
        accessory.view.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        tv.inputAccessoryView = accessory.view

        // Update accessory width once the text view is in a window
        DispatchQueue.main.async { [weak tv, weak accessory] in
            guard let tv = tv, let accessoryView = accessory?.view else { return }
            let width = tv.window?.windowScene?.screen.bounds.width ?? tv.window?.bounds.width ?? tv.bounds.width
            if accessoryView.frame.width != width {
                accessoryView.frame.size.width = width
            }
        }

        context.coordinator.textView = tv

        DispatchQueue.main.async {
            contentHeight = tv.contentSize.height
        }

        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.setNeedsLayout()
        uiView.layoutIfNeeded()

        if isFocused && !uiView.isFirstResponder {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                if isFocused && !uiView.isFirstResponder {
                    uiView.becomeFirstResponder()
                }
            }
        } else if !isFocused && uiView.isFirstResponder {
            DispatchQueue.main.async {
                uiView.resignFirstResponder()
            }
        }

        // Handle formatting commands
        if let cmd = command {
            applyCommand(cmd, in: uiView)
            attributedText = AttributedString(uiView.attributedText)
            selectedRange = uiView.selectedRange
            DispatchQueue.main.async { command = nil }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: StructuredTextEditor
        weak var textView: UITextView?

        init(_ parent: StructuredTextEditor) { self.parent = parent }

        func textViewDidChange(_ textView: UITextView) {
            parent.attributedText = AttributedString(textView.attributedText)
            textView.setNeedsLayout()
            textView.layoutIfNeeded()
            DispatchQueue.main.async {
                self.parent.contentHeight = textView.contentSize.height
            }
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            parent.selectedRange = textView.selectedRange
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            parent.isFocused = true
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            parent.isFocused = false
        }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            // Backspace at start of empty block → delete block
            if text.isEmpty && range.location == 0 && range.length == 0 {
                let content = textView.text ?? ""
                if content.isEmpty {
                    parent.onDeleteEmpty()
                    return false
                }
            }

            return true
        }
    }

    // MARK: - Formatting Helpers

    private func applyCommand(_ cmd: FormattingCommand, in textView: UITextView) {
        switch cmd {
        case .toggleBold:    toggleTrait(.traitBold, in: textView)
        case .toggleItalic:  toggleTrait(.traitItalic, in: textView)
        case .toggleUnderline: toggleUnderline(in: textView)
        case .alignLeft: setAlignment(.left, in: textView)
        case .alignCenter: setAlignment(.center, in: textView)
        case .alignRight: setAlignment(.right, in: textView)
        case .bullets: insertBullets(in: textView)
        case .numbered: insertNumbered(in: textView)
        case .increaseFontSize: adjustFontSize(by: 2, in: textView)
        case .decreaseFontSize: adjustFontSize(by: -2, in: textView)
        }
    }

    private func toggleTrait(_ trait: UIFontDescriptor.SymbolicTraits, in textView: UITextView) {
        let range = textView.selectedRange
        if range.length == 0 {
            let currentFont = (textView.typingAttributes[.font] as? UIFont) ?? .preferredFont(forTextStyle: .body)
            let enabled = !currentFont.fontDescriptor.symbolicTraits.contains(trait)
            var traits = currentFont.fontDescriptor.symbolicTraits
            if enabled { traits.insert(trait) } else { traits.remove(trait) }
            if let desc = currentFont.fontDescriptor.withSymbolicTraits(traits) {
                textView.typingAttributes[.font] = UIFont(descriptor: desc, size: currentFont.pointSize)
            }
            return
        }
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        mutable.enumerateAttribute(.font, in: range, options: []) { value, subrange, _ in
            let baseFont = (value as? UIFont) ?? .preferredFont(forTextStyle: .body)
            let hasTrait = baseFont.fontDescriptor.symbolicTraits.contains(trait)
            var traits = baseFont.fontDescriptor.symbolicTraits
            if hasTrait { traits.remove(trait) } else { traits.insert(trait) }
            if let desc = baseFont.fontDescriptor.withSymbolicTraits(traits) {
                mutable.addAttribute(.font, value: UIFont(descriptor: desc, size: baseFont.pointSize), range: subrange)
            }
        }
        textView.attributedText = mutable
        textView.selectedRange = range
    }

    private func toggleUnderline(in textView: UITextView) {
        let range = textView.selectedRange
        if range.length == 0 {
            let current = (textView.typingAttributes[.underlineStyle] as? Int) ?? 0
            textView.typingAttributes[.underlineStyle] = current == 0 ? NSUnderlineStyle.single.rawValue : 0
            return
        }
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        var hasUnderline = false
        mutable.enumerateAttribute(.underlineStyle, in: range, options: []) { value, _, stop in
            if let v = value as? Int, v != 0 { hasUnderline = true; stop.pointee = true }
        }
        if hasUnderline {
            mutable.removeAttribute(.underlineStyle, range: range)
        } else {
            mutable.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range)
        }
        textView.attributedText = mutable
        textView.selectedRange = range
    }

    // MARK: - Paragraph & Text Helpers

    private func setAlignment(_ alignment: NSTextAlignment, in textView: UITextView) {
        let text = textView.text as NSString
        let sel = textView.selectedRange.length > 0 ? textView.selectedRange : text.paragraphRange(for: textView.selectedRange)
        setParagraphStyleAlignment(.some(alignment), in: textView, range: sel)
    }

    private func setParagraphStyleAlignment(_ alignment: NSTextAlignment?, in textView: UITextView, range: NSRange) {
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        let text = mutable.string as NSString
        let start = text.paragraphRange(for: NSRange(location: range.location, length: 0)).location
        let endRange = text.paragraphRange(for: NSRange(location: max(0, range.location + range.length - 1), length: 0))
        let end = endRange.location + endRange.length
        var pos = start
        while pos < end {
            let pr = text.paragraphRange(for: NSRange(location: pos, length: 0))
            let style = (mutable.attribute(.paragraphStyle, at: pr.location, effectiveRange: nil) as? NSMutableParagraphStyle) ?? NSMutableParagraphStyle()
            if let alignment = alignment { style.alignment = alignment }
            mutable.addAttribute(.paragraphStyle, value: style, range: pr)
            pos = pr.location + pr.length
        }
        textView.attributedText = mutable
    }

    private func adjustFontSize(by delta: CGFloat, in textView: UITextView) {
        let range = textView.selectedRange
        if range.length == 0 {
            let currentFont = (textView.typingAttributes[.font] as? UIFont) ?? .preferredFont(forTextStyle: .body)
            let newSize = max(10, min(72, currentFont.pointSize + delta))
            textView.typingAttributes[.font] = currentFont.withSize(newSize)
            return
        }
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        mutable.enumerateAttribute(.font, in: range, options: []) { value, subrange, _ in
            let baseFont = (value as? UIFont) ?? .preferredFont(forTextStyle: .body)
            let newSize = max(10, min(72, baseFont.pointSize + delta))
            mutable.addAttribute(.font, value: baseFont.withSize(newSize), range: subrange)
        }
        textView.attributedText = mutable
        textView.selectedRange = range
    }

    private func insertBullets(in textView: UITextView) {
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        let text = mutable.string as NSString
        let ranges = paragraphsCoveringSelection(in: textView)
        var offset = 0
        for pr in ranges {
            let insertLocation = pr.location + offset
            if text.substring(with: NSRange(location: insertLocation, length: min(2, pr.length))) == "• " { continue }
            let attrs = mutable.attributes(at: max(0, min(insertLocation, mutable.length - 1)), effectiveRange: nil)
            let prefix = NSAttributedString(string: "• ", attributes: attrs)
            mutable.insert(prefix, at: insertLocation)
            offset += 2
        }
        textView.attributedText = mutable
        var sel = textView.selectedRange
        sel.length += offset
        textView.selectedRange = sel
    }

    private func insertNumbered(in textView: UITextView) {
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        let text = mutable.string as NSString
        let ranges = paragraphsCoveringSelection(in: textView)
        var offset = 0
        for (idx, pr) in ranges.enumerated() {
            let insertLocation = pr.location + offset
            let lineStart = text.substring(with: NSRange(location: insertLocation, length: min(4, pr.length)))
            let already = lineStart.range(of: "^[0-9]+\\. ", options: .regularExpression) != nil
            if already { continue }
            let attrs = mutable.attributes(at: max(0, min(insertLocation, mutable.length - 1)), effectiveRange: nil)
            let prefixStr = "\(idx + 1). "
            let prefix = NSAttributedString(string: prefixStr, attributes: attrs)
            mutable.insert(prefix, at: insertLocation)
            offset += (prefixStr as NSString).length
        }
        textView.attributedText = mutable
        var sel = textView.selectedRange
        sel.length += offset
        textView.selectedRange = sel
    }

    private func paragraphsCoveringSelection(in textView: UITextView) -> [NSRange] {
        let text = textView.text as NSString
        let sel = textView.selectedRange
        let fullStart = text.paragraphRange(for: NSRange(location: sel.location, length: 0)).location
        let endRange = text.paragraphRange(for: NSRange(location: max(0, sel.location + sel.length - 1), length: 0))
        let fullEnd = endRange.location + endRange.length
        var ranges: [NSRange] = []
        var pos = fullStart
        while pos < fullEnd {
            let pr = text.paragraphRange(for: NSRange(location: pos, length: 0))
            ranges.append(pr)
            pos = pr.location + pr.length
        }
        if ranges.isEmpty { ranges = [text.paragraphRange(for: sel)] }
        return ranges
    }
}

