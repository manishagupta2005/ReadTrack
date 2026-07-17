//
//  AppTheme.swift
//  ReadTrack
//
//  Created by Manisha on 16/07/26.
//

import SwiftUI

enum AppTheme {

    static func backgroundGradient(for colorScheme: ColorScheme) -> LinearGradient {
        switch colorScheme {
        case .dark:
            LinearGradient(
                colors: [Color(hex: 0x1C1A17), Color(hex: 0x12100E)],
                startPoint: .top,
                endPoint: .bottom
            )
        default:
            LinearGradient(
                colors: [Color(hex: 0xFFF8F0), Color(hex: 0xF0E6D6)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    static let timerGradient = LinearGradient(
        colors: [Color(hex: 0xD4A853), Color(hex: 0xC97B2A)],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let accent = Color.accentColor

    static func primaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color(hex: 0xF5E6D0) : Color(hex: 0x3D2B1F)
    }

    static func secondaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color(hex: 0xB8A080) : Color(hex: 0x8B7355)
    }

    static func formatReadingTime(_ seconds: TimeInterval) -> String {
        let total = Int(max(0, seconds))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60

        if h > 0 {
            return String(format: "%dh %dm %ds", h, m, s)
        } else if m > 0 {
            return String(format: "%dm %ds", m, s)
        } else {
            return String(format: "%ds", s)
        }
    }

    static func cleanConciseTitle(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let separators = [" — ", " – ", " | ", " - ", " : "]
        for sep in separators {
            if let range = text.range(of: sep, options: .backwards) {
                let suffix = text[range.upperBound...]
                if suffix.count < 40 {
                    text = String(text[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
        }
        if text.count > 46 {
            let truncated = String(text.prefix(44))
            if let lastSpace = truncated.range(of: " ", options: .backwards) {
                text = String(truncated[..<lastSpace.lowerBound]) + "..."
            } else {
                text = truncated + "..."
            }
        }
        return text.isEmpty ? "Untitled Article" : text
    }
}


extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

extension View {
    func appCardStyle(colorScheme: ColorScheme, cornerRadius: CGFloat = 14) -> some View {
        self
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(colorScheme == .dark ? Color(hex: 0x2A2723).opacity(0.4) : Color.white.opacity(0.65))
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(colorScheme == .dark ? Color.white.opacity(0.15) : Color.white.opacity(0.85), lineWidth: 1)
            }
            .shadow(color: colorScheme == .dark ? Color.black.opacity(0.3) : Color(hex: 0x3D2B1F).opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

