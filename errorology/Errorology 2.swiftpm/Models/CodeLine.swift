import SwiftUI

enum VSColor {
    static let keyword  = Color(red: 0.337, green: 0.612, blue: 0.839)
    static let type     = Color(red: 0.306, green: 0.788, blue: 0.690)
    static let variable = Color(red: 0.612, green: 0.863, blue: 0.996)
    static let string   = Color(red: 0.808, green: 0.569, blue: 0.471)
    static let number   = Color(red: 0.710, green: 0.808, blue: 0.659)
    static let method   = Color(red: 0.863, green: 0.863, blue: 0.667)
    static let plain    = Color(red: 0.831, green: 0.831, blue: 0.831)
    static let comment  = Color(red: 0.42,  green: 0.56,  blue: 0.35)
    static let punct    = Color(red: 0.808, green: 0.808, blue: 0.808)
}

struct CodeToken {
    let text: String
    let color: Color
}

struct CodeLine: Identifiable {
    let id = UUID()
    let tokens: [CodeToken]

    init(_ tokens: [CodeToken]) {
        self.tokens = tokens
    }

    init(_ text: String, _ color: Color) {
        self.tokens = [CodeToken(text: text, color: color)]
    }
}
