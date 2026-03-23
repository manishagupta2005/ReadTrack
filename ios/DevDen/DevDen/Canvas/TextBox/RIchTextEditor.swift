//
//  RichTextEditor.swift
//  DevDen
//
//  Created by Kartik Kaushik on 16/02/26.
//

import SwiftUI
import UIKit

extension NSNotification.Name {
    static let undoTextEdits = NSNotification.Name("UndoTextEdits")
    static let redoTextEdits = NSNotification.Name("RedoTextEdits")
}

// MARK: - Rich Text Editor
enum FormattingCommand: Equatable {
    case toggleBold, toggleItalic, toggleUnderline
    case alignLeft, alignCenter, alignRight
    case bullets, numbered
    case increaseFontSize, decreaseFontSize
    case textColor
}

struct RichTextEditor: UIViewRepresentable {
    @Binding var attributedText: AttributedString
    @Binding var alignment: TextAlignment
    @Binding var isFocused: Bool
    @Binding var selectedRange: NSRange
    @Binding var command: FormattingCommand?
    @Binding var contentHeight: CGFloat
    
    var maxWidth: CGFloat = 300

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.textContainerInset = .zero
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
                mutable.addAttribute(.font, value: UIFont.systemFont(ofSize: 18), range: range)
            }
        }
        tv.attributedText = mutable

        tv.typingAttributes = [
            .font: UIFont.systemFont(ofSize: 18),
            .foregroundColor: UIColor.label
        ]

        applyParagraphAlignment(in: tv, alignment: alignment)
        
        // Report initial size
        DispatchQueue.main.async {
            contentHeight = tv.contentSize.height
        }
        
        context.coordinator.textView = tv
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.handleUndo), name: .undoTextEdits, object: nil)
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.handleRedo), name: .redoTextEdits, object: nil)
        
        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        // Force layout to recalculate
        uiView.setNeedsLayout()
        uiView.layoutIfNeeded()
        
        // Sync focus state
        if isFocused && !uiView.isFirstResponder {
            uiView.becomeFirstResponder()
        } else if !isFocused && uiView.isFirstResponder {
            uiView.resignFirstResponder()
        }

        // Update text only if changed
        let incoming = NSAttributedString(attributedText)
        if uiView.attributedText.string != incoming.string {
            let currentSelection = uiView.selectedRange
            uiView.attributedText = incoming
            
            if currentSelection.location <= incoming.length {
                uiView.selectedRange = currentSelection
            }
        }

        applyParagraphAlignment(in: uiView, alignment: alignment)

        if uiView.selectedRange != selectedRange {
            let clamped = clampRange(selectedRange, for: uiView.attributedText.string)
            uiView.selectedRange = clamped
        }

        // Handle formatting commands
        if let cmd = command {
            switch cmd {
            case .toggleBold: toggleTrait(.traitBold, in: uiView)
            case .toggleItalic: toggleTrait(.traitItalic, in: uiView)
            case .toggleUnderline: toggleUnderline(in: uiView)
            case .alignLeft: setAlignment(.left, in: uiView)
            case .alignCenter: setAlignment(.center, in: uiView)
            case .alignRight: setAlignment(.right, in: uiView)
            case .bullets: insertBullets(in: uiView)
            case .numbered: insertNumbered(in: uiView)
            case .increaseFontSize: adjustFontSize(by: 2, in: uiView)
            case .decreaseFontSize: adjustFontSize(by: -2, in: uiView)
            case .textColor: break
            }
            self.attributedText = AttributedString(uiView.attributedText)
            self.selectedRange = uiView.selectedRange
            DispatchQueue.main.async { self.command = nil }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: RichTextEditor
        weak var textView: UITextView?

        init(_ parent: RichTextEditor) { self.parent = parent }

        @objc func handleUndo() {
            if textView?.isFirstResponder == true {
                textView?.undoManager?.undo()
            }
        }
        
        @objc func handleRedo() {
            if textView?.isFirstResponder == true {
                textView?.undoManager?.redo()
            }
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.attributedText = AttributedString(textView.attributedText)
            // Force layout before measuring
            textView.setNeedsLayout()
            textView.layoutIfNeeded()
            // Update content size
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
    }
    
    func clampRange(_ range: NSRange, for string: String) -> NSRange {
        let length = (string as NSString).length
        let loc = max(0, min(range.location, length))
        let len = max(0, min(range.length, length - loc))
        return NSRange(location: loc, length: len)
    }

    func nsTextAlignment(from alignment: TextAlignment) -> NSTextAlignment {
        switch alignment {
        case .leading: return .natural
        case .center: return .center
        case .trailing: return .right
        }
    }

    static func paragraphRange(for range: NSRange, in text: NSString) -> NSRange {
        text.paragraphRange(for: range)
    }

    func applyParagraphAlignment(in textView: UITextView, alignment: TextAlignment) {
        let fullRange = NSRange(location: 0, length: (textView.text as NSString).length)
        setParagraphStyleAlignment(.some(nsTextAlignment(from: alignment)), in: textView, range: fullRange)
    }

    func setAlignment(_ alignment: NSTextAlignment, in textView: UITextView) {
        let text = textView.text as NSString
        let sel = textView.selectedRange.length > 0 ? textView.selectedRange : Self.paragraphRange(for: textView.selectedRange, in: text)
        setParagraphStyleAlignment(.some(alignment), in: textView, range: sel)
    }

    func setParagraphStyleAlignment(_ alignment: NSTextAlignment?, in textView: UITextView, range: NSRange) {
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        let text = mutable.string as NSString
        let start = text.paragraphRange(for: NSRange(location: range.location, length: 0)).location
        let endRange = text.paragraphRange(for: NSRange(location: range.location + range.length, length: 0))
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

    func toggleTrait(_ trait: UIFontDescriptor.SymbolicTraits, in textView: UITextView) {
        let range = textView.selectedRange
        if range.length == 0 {
            let currentFont = (textView.typingAttributes[.font] as? UIFont) ?? UIFont.systemFont(ofSize: UIFont.labelFontSize)
            let enabled = !currentFont.fontDescriptor.symbolicTraits.contains(trait)
            let toggled = font(currentFont, toggling: trait, enable: enabled)
            textView.typingAttributes[.font] = toggled
            return
        }
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        mutable.enumerateAttribute(.font, in: range, options: []) { value, subrange, _ in
            let baseFont = (value as? UIFont) ?? UIFont.systemFont(ofSize: UIFont.labelFontSize)
            let hasTrait = baseFont.fontDescriptor.symbolicTraits.contains(trait)
            let toggled = font(baseFont, toggling: trait, enable: !hasTrait)
            mutable.addAttribute(.font, value: toggled, range: subrange)
        }
        textView.attributedText = mutable
        textView.selectedRange = range
    }

    func toggleUnderline(in textView: UITextView) {
        let range = textView.selectedRange
        if range.length == 0 {
            let current = (textView.typingAttributes[.underlineStyle] as? Int) ?? 0
            let next = (current == NSUnderlineStyle.single.rawValue) ? 0 : NSUnderlineStyle.single.rawValue
            textView.typingAttributes[.underlineStyle] = next
            return
        }
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        var hasUnderline = false
        mutable.enumerateAttribute(.underlineStyle, in: range, options: []) { value, _, stop in
            if let intVal = value as? Int, intVal != 0 { hasUnderline = true; stop.pointee = true }
        }
        if hasUnderline {
            mutable.removeAttribute(.underlineStyle, range: range)
        } else {
            mutable.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range)
        }
        textView.attributedText = mutable
        textView.selectedRange = range
    }

    func font(_ base: UIFont, toggling trait: UIFontDescriptor.SymbolicTraits, enable: Bool) -> UIFont {
        var traits = base.fontDescriptor.symbolicTraits
        if enable { traits.insert(trait) } else { traits.remove(trait) }
        if let desc = base.fontDescriptor.withSymbolicTraits(traits) {
            return UIFont(descriptor: desc, size: base.pointSize)
        }
        return base
    }

    func adjustFontSize(by delta: CGFloat, in textView: UITextView) {
        let range = textView.selectedRange
        if range.length == 0 {
            let currentFont = (textView.typingAttributes[.font] as? UIFont) ?? .systemFont(ofSize: 18)
            let newSize = max(10, min(72, currentFont.pointSize + delta))
            textView.typingAttributes[.font] = currentFont.withSize(newSize)
            return
        }
        let mutable = NSMutableAttributedString(attributedString: textView.attributedText)
        mutable.enumerateAttribute(.font, in: range, options: []) { value, subrange, _ in
            let baseFont = (value as? UIFont) ?? .systemFont(ofSize: 18)
            let newSize = max(10, min(72, baseFont.pointSize + delta))
            mutable.addAttribute(.font, value: baseFont.withSize(newSize), range: subrange)
        }
        textView.attributedText = mutable
        textView.selectedRange = range
    }

    func insertBullets(in textView: UITextView) {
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

    func insertNumbered(in textView: UITextView) {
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

    func paragraphsCoveringSelection(in textView: UITextView) -> [NSRange] {
        let text = textView.text as NSString
        let sel = textView.selectedRange
        let fullStart = text.paragraphRange(for: NSRange(location: sel.location, length: 0)).location
        let endRange = text.paragraphRange(for: NSRange(location: sel.location + sel.length, length: 0))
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
