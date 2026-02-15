//
//  SnippetHighlightingView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import UIKit

struct EditorTextView: UIViewRepresentable {

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()

        textView.delegate = context.coordinator
        textView.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.backgroundColor = .clear
        textView.autocorrectionType = .no
        textView.autocapitalizationType = .none
        textView.smartDashesType = .no
        textView.smartQuotesType = .no
        textView.smartInsertDeleteType = .no

        textView.text = """
        if (x > 0) {
            return x
        } else {
            for i in 0..<10 {
                while true {
                    return i
                }
            }
        }
        """

        highlight(textView)

        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        // no-op
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        func textViewDidChange(_ textView: UITextView) {
            highlight(textView)
        }
    }
}
import UIKit

func highlight(_ textView: UITextView) {
    let text = textView.text as NSString
    let attributed = NSMutableAttributedString(string: text as String)

    let fullRange = NSRange(location: 0, length: text.length)

    attributed.addAttribute(
        .font,
        value: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular),
        range: fullRange
    )

    let pattern = "\\b(if|else|for|while|return)\\b"
    let regex = try! NSRegularExpression(pattern: pattern)

    for match in regex.matches(in: text as String, range: fullRange) {
        attributed.addAttribute(
            .foregroundColor,
            value: UIColor.systemBlue,
            range: match.range
        )
    }

    textView.textStorage.setAttributedString(attributed)
}

struct SnippetHighlightingView: View {
    var body: some View {
        EditorTextView()
                    
    }
}

#Preview {
    SnippetHighlightingView()
}
