import SwiftUI

// MARK: - Badge Style per error type
struct BadgeStyle {
    let gradientColors: [Color]
    let accentColor: Color
    let icon: String
    let badgeEmoji: String
    let tier: BadgeTier
}

enum BadgeTier: String {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case legendary = "Legendary"
    
    var tierColors: [Color] {
        switch self {
        case .bronze:   return [Color(hue: 0.07, saturation: 0.7, brightness: 0.75), Color(hue: 0.07, saturation: 0.5, brightness: 0.45)]
        case .silver:   return [Color(hue: 0.58, saturation: 0.15, brightness: 0.92), Color(hue: 0.58, saturation: 0.1, brightness: 0.55)]
        case .gold:     return [Color(hue: 0.12, saturation: 0.9, brightness: 1.0), Color(hue: 0.1, saturation: 0.8, brightness: 0.65)]
        case .legendary: return [Color(hue: 0.75, saturation: 0.8, brightness: 1.0), Color(hue: 0.65, saturation: 0.9, brightness: 0.7)]
        }
    }
}

extension ErrorItem {
    var badgeStyle: BadgeStyle {
        switch id {
        case "syntax-error":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.02, saturation: 0.85, brightness: 0.95), Color(hue: 0.05, saturation: 0.9, brightness: 0.6)],
                accentColor: Color(hue: 0.02, saturation: 0.85, brightness: 0.95),
                icon: "text.badge.xmark",
                badgeEmoji: "📝",
                tier: .bronze
            )
        case "type-mismatch":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.55, saturation: 0.9, brightness: 0.95), Color(hue: 0.6, saturation: 0.85, brightness: 0.6)],
                accentColor: Color(hue: 0.55, saturation: 0.9, brightness: 0.95),
                icon: "arrow.left.arrow.right.circle.fill",
                badgeEmoji: "🔀",
                tier: .bronze
            )
        case "undeclared-variable":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.08, saturation: 0.8, brightness: 0.95), Color(hue: 0.08, saturation: 0.9, brightness: 0.55)],
                accentColor: Color(hue: 0.08, saturation: 0.8, brightness: 0.95),
                icon: "questionmark.circle.fill",
                badgeEmoji: "❓",
                tier: .bronze
            )
        case "redeclaration-variable":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.12, saturation: 0.85, brightness: 1.0), Color(hue: 0.1, saturation: 0.9, brightness: 0.6)],
                accentColor: Color(hue: 0.12, saturation: 0.85, brightness: 1.0),
                icon: "rectangle.on.rectangle.angled.fill",
                badgeEmoji: "♻️",
                tier: .silver
            )
        case "invalid-function-call":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.85, saturation: 0.75, brightness: 0.95), Color(hue: 0.82, saturation: 0.8, brightness: 0.6)],
                accentColor: Color(hue: 0.85, saturation: 0.75, brightness: 0.95),
                icon: "bolt.horizontal.circle.fill",
                badgeEmoji: "⚡",
                tier: .silver
            )
        case "null-pointer":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.0, saturation: 0.9, brightness: 0.95), Color(hue: 0.97, saturation: 0.8, brightness: 0.55)],
                accentColor: Color(hue: 0.0, saturation: 0.9, brightness: 0.95),
                icon: "exclamationmark.triangle.fill",
                badgeEmoji: "💥",
                tier: .silver
            )
        case "arithmetic-exception":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.15, saturation: 0.9, brightness: 1.0), Color(hue: 0.13, saturation: 0.85, brightness: 0.65)],
                accentColor: Color(hue: 0.15, saturation: 0.9, brightness: 1.0),
                icon: "divide.circle.fill",
                badgeEmoji: "➗",
                tier: .gold
            )
        case "index out of bounds":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.45, saturation: 0.85, brightness: 0.9), Color(hue: 0.48, saturation: 0.9, brightness: 0.55)],
                accentColor: Color(hue: 0.45, saturation: 0.85, brightness: 0.9),
                icon: "rectangle.stack.badge.minus",
                badgeEmoji: "📦",
                tier: .gold
            )
        case "Infinite loop":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.25, saturation: 0.85, brightness: 0.9), Color(hue: 0.28, saturation: 0.9, brightness: 0.5)],
                accentColor: Color(hue: 0.25, saturation: 0.85, brightness: 0.9),
                icon: "infinity.circle.fill",
                badgeEmoji: "🔁",
                tier: .gold
            )
        case "Stack overflow":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.62, saturation: 0.85, brightness: 0.95), Color(hue: 0.65, saturation: 0.9, brightness: 0.6)],
                accentColor: Color(hue: 0.62, saturation: 0.85, brightness: 0.95),
                icon: "tray.full.fill",
                badgeEmoji: "🗂️",
                tier: .legendary
            )
        case "memory-leak":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.78, saturation: 0.85, brightness: 0.95), Color(hue: 0.75, saturation: 0.9, brightness: 0.55)],
                accentColor: Color(hue: 0.78, saturation: 0.85, brightness: 0.95),
                icon: "memorychip.fill",
                badgeEmoji: "🧠",
                tier: .legendary
            )
        case "thread-deadlock":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.93, saturation: 0.8, brightness: 0.95), Color(hue: 0.9, saturation: 0.85, brightness: 0.55)],
                accentColor: Color(hue: 0.93, saturation: 0.8, brightness: 0.95),
                icon: "lock.rotation",
                badgeEmoji: "🔒",
                tier: .legendary
            )
        case "mastery-compile":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.1, saturation: 0.9, brightness: 1.0), Color(hue: 0.05, saturation: 1.0, brightness: 0.7)],
                accentColor: Color(hue: 0.1, saturation: 0.9, brightness: 1.0),
                icon: "hammer.fill",
                badgeEmoji: "🛠️",
                tier: .legendary
            )
        case "mastery-runtime":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.6, saturation: 0.9, brightness: 1.0), Color(hue: 0.65, saturation: 1.0, brightness: 0.7)],
                accentColor: Color(hue: 0.6, saturation: 0.9, brightness: 1.0),
                icon: "bolt.fill",
                badgeEmoji: "⚡",
                tier: .legendary
            )
        case "mastery-system":
            return BadgeStyle(
                gradientColors: [Color(hue: 0.8, saturation: 0.9, brightness: 1.0), Color(hue: 0.85, saturation: 1.0, brightness: 0.7)],
                accentColor: Color(hue: 0.8, saturation: 0.9, brightness: 1.0),
                icon: "exclamationmark.triangle.fill",
                badgeEmoji: "🔥",
                tier: .legendary
            )
        default:
            return BadgeStyle(
                gradientColors: [Color.orange, Color.red],
                accentColor: .orange,
                icon: "star.fill",
                badgeEmoji: "⭐",
                tier: .bronze
            )
        }
    }
}

// MARK: - Main Badge Card

struct BadgeCardView: View {
    let error: ErrorItem
    let isUnlocked: Bool
    
    @State private var shimmerOffset: CGFloat = -200
    @State private var bounceScale: CGFloat = 1.0
    @State private var glowPulse: Bool = false
    @State private var rotationDegree: Double = 0
    
    private var style: BadgeStyle { error.badgeStyle }
    private var isMastery: Bool { error.id.hasPrefix("mastery") }
    
    var body: some View {
        VStack(spacing: 10) {
            badgeShape
            
            VStack(spacing: 3) {
                Text(error.title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(isUnlocked ? .white : .white.opacity(0.35))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                if isUnlocked {
                    Text(style.tier.rawValue)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(style.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(style.accentColor.opacity(0.18))
                        )
                } else {
                    Text("Locked")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.25))
                }
            }
            .padding(.horizontal, 6)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    isUnlocked
                    ? LinearGradient(colors: [style.gradientColors[0].opacity(0.18), style.gradientColors[1].opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    : LinearGradient(colors: [Color.white.opacity(0.04), Color.white.opacity(0.02)], startPoint: .top, endPoint: .bottom)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    isUnlocked
                    ? LinearGradient(colors: [style.gradientColors[0].opacity(isMastery ? 0.9 : 0.6), style.gradientColors[0].opacity(isMastery ? 0.3 : 0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    : LinearGradient(colors: [Color.white.opacity(0.08), Color.clear], startPoint: .top, endPoint: .bottom),
                    lineWidth: isMastery && isUnlocked ? 2.5 : 1.2
                )
        )
        .shadow(color: isUnlocked ? style.accentColor.opacity(glowPulse ? (isMastery ? 0.55 : 0.35) : (isMastery ? 0.25 : 0.15)) : .clear, radius: isMastery ? 24 : 18, y: 4)
        .scaleEffect(bounceScale)
        .onAppear {
            if isUnlocked {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    glowPulse = true
                }
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false).delay(0.5)) {
                    shimmerOffset = 300
                }
                if isMastery {
                    withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
                        rotationDegree = 360
                    }
                }
            }
        }
    }
    
    // MARK: - Shield Badge Shape
    @ViewBuilder
    private var badgeShape: some View {
        ZStack {
            // Outer glow ring (unlocked only)
            if isUnlocked {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [style.accentColor.opacity(isMastery ? 0.45 : 0.3), .clear],
                            center: .center,
                            startRadius: 24,
                            endRadius: 46
                        )
                    )
                    .frame(width: 80, height: 80)
                    .blur(radius: 6)
                
                if isMastery {
                    // Rotating Starburst
                    ZStack {
                        ForEach(0..<6) { i in
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [style.accentColor.opacity(0.8), .clear],
                                        startPoint: .center,
                                        endPoint: .top
                                    )
                                )
                                .frame(width: 3, height: 90)
                                .rotationEffect(.degrees(Double(i) * 30))
                        }
                    }
                    .rotationEffect(.degrees(rotationDegree))
                }
            }
            
            // Shield background
            ShieldShape()
                .fill(
                    isUnlocked
                    ? LinearGradient(
                        colors: style.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    : LinearGradient(
                        colors: [Color.white.opacity(0.12), Color.white.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 58, height: 62)
                .shadow(color: isUnlocked ? style.accentColor.opacity(0.5) : .clear, radius: 10, y: 5)
            
            // Inner shield highlight
            if isUnlocked {
                ShieldShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                    .frame(width: 58, height: 62)
                
                // Shimmer sweep
                ShieldShape()
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.white.opacity(0.4), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 58, height: 62)
                    .offset(x: shimmerOffset)
                    .clipped()
                    .clipShape(ShieldShape())
            }
            
            // Shield border
            ShieldShape()
                .stroke(
                    isUnlocked
                    ? LinearGradient(colors: [Color.white.opacity(0.6), style.gradientColors[0].opacity(0.3)], startPoint: .top, endPoint: .bottom)
                    : LinearGradient(colors: [Color.white.opacity(0.12), Color.clear], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1.5
                )
                .frame(width: 58, height: 62)
            
            // Icon inside shield
            Image(systemName: style.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(
                    isUnlocked
                    ? LinearGradient(colors: [Color.white, Color.white.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                    : LinearGradient(colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: isUnlocked ? .black.opacity(0.3) : .clear, radius: 4, y: 2)
                .offset(y: -4)
            
            if !isUnlocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(6)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(0.4))
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 0.5))
                    )
                    .offset(x: 18, y: 20)
            }
        }
        .saturation(isUnlocked ? 1.0 : 0.0)
    }
}

// MARK: - Shield Shape

struct ShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        // Top left arc start
        path.move(to: CGPoint(x: w * 0.5, y: 0))
        path.addLine(to: CGPoint(x: w * 0.95, y: h * 0.08))
        path.addCurve(
            to: CGPoint(x: w * 0.95, y: h * 0.52),
            control1: CGPoint(x: w * 1.05, y: h * 0.15),
            control2: CGPoint(x: w * 1.05, y: h * 0.42)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h),
            control1: CGPoint(x: w * 0.95, y: h * 0.78),
            control2: CGPoint(x: w * 0.72, y: h * 0.94)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.05, y: h * 0.52),
            control1: CGPoint(x: w * 0.28, y: h * 0.94),
            control2: CGPoint(x: w * 0.05, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.05, y: h * 0.08),
            control1: CGPoint(x: -w * 0.05, y: h * 0.42),
            control2: CGPoint(x: -w * 0.05, y: h * 0.15)
        )
        path.closeSubpath()
        return path
    }
}
