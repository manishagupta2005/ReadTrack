import SwiftUI

struct PremiumBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(white: 0.12), Color(white: 0.05), .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Top Right Glow (Orange/Primary)
            Circle()
                .fill(Color.orange.opacity(0.12))
                .blur(radius: 100)
                .frame(width: 350, height: 350)
                .offset(x: 150, y: -250)
                .ignoresSafeArea()
            
            // Bottom Left Glow (Subtle Blue/Secondary)
            Circle()
                .fill(Color.blue.opacity(0.08))
                .blur(radius: 120)
                .frame(width: 400, height: 400)
                .offset(x: -150, y: 300)
                .ignoresSafeArea()
        }
    }
}
