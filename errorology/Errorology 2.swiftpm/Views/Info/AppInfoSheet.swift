import SwiftUI

struct AppInfoSheet: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 36) {
                    
                    headerSection
                        .padding(.top, 20)
                    
                    VStack(spacing: 32) {
                        philosophySection
                        featuresSection
                        creditsSection
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 60)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 16) {
            // App Icon
            Image("AppLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
           // .shadow(color: .orange.opacity(0.3), radius: 15, y: 5)
            
            VStack(spacing: 4) {
                Text("Errorology")
                    .font(.title)
                    .bold()
                
                Text("Version 1.0")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Philosophy
    private var philosophySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Our Philosophy")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.orange)
            
            Text("Errors aren't just red text in a console.\nThey are the heartbeat of logical flow.\nErrorology helps you bridge the gap between\nabstract code and concrete execution,\nturning debugging from a mystery\ninto a visual playground.")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.85))
                .lineSpacing(6)
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }
    
    // MARK: - Features
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Features")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.orange)
            
            VStack(spacing: 0) {
                FeatureRow(
                    icon: "sparkles.tv.fill",
                    title: "Visual Simulations",
                    description: "Watch how code actually fails with real-time feedback and animated stack interactions."
                )
                
                Divider().background(Color.white.opacity(0.1)).padding(.leading, 64)
                
                FeatureRow(
                    icon: "brain.head.profile.fill",
                    title: "Conceptual Quizes",
                    description: "Reinforce what you've learned through curated assessments tailored to each error domain."
                )
                
                Divider().background(Color.white.opacity(0.1)).padding(.leading, 64)
                
                FeatureRow(
                    icon: "medal.fill",
                    title: "Badge Rewards",
                    description: "Earn high-fidelity badges as you master topics, showcasing your debugging expertise."
                )
                
                Divider().background(Color.white.opacity(0.1)).padding(.leading, 64)
                
                FeatureRow(
                    icon: "hand.tap.fill",
                    title: "Interactive UI",
                    description: "Built with premium glassmorphism and haptics for a fluid, responsive learning environment."
                )
            }
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }
    

    
    // MARK: - Credits
    private var creditsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Credits")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.orange)
            
            VStack(spacing: 0) {
                CreditRow(icon: "person.fill", label: "Developer", value: "Manisha Gupta")
                Divider().background(Color.white.opacity(0.1)).padding(.leading, 72)
                CreditRow(icon: "swift", label: "Made for", value: "WWDC26 Student Swift Challenge")
            }
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }
}

// MARK: - Helper Views
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.orange)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.white.opacity(0.85))
                    .lineSpacing(4)
            }
        }
        .padding(20)
    }
}

struct CreditRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.orange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(value)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

#Preview {
    AppInfoSheet()
}
