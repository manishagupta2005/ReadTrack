import SwiftUI

struct ErrorExplanationSheet: View {
    let error: ErrorItem
    @ObservedObject var userData: UserData

    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Hero Header ───────────────────────────────────────────
                    HStack(alignment: .top, spacing: 16) {

                        // Icon: black bg + orange accent border
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.accentColor.opacity(0.6))
                                .frame(width: 64, height: 64)
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.black)
                                .frame(width: 54, height: 54)
                            Image(systemName: error.animationType.iconName)
                                .font(.title2.bold())
                                .foregroundStyle(Color.accentColor)
                        }

                        // Title + Definition
                        VStack(alignment: .leading, spacing: 6) {
                            Text(error.title)
                                .font(.title2.bold())
                                .foregroundStyle(.primary)

                            Text(error.definition)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .lineSpacing(1)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 24)

                    Divider()

                    // ── Common Causes ─────────────────────────────────────────
                    SectionBlock(title: "Common Causes", items: error.commonCauses)
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 24)

                    Divider()

                    // ── How to Fix ────────────────────────────────────────────
                    SectionBlock(title: "How to Fix", items: error.fixTips)
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 24)

                    Divider()

                    // ── Visualize Concept Button ──────────────────────────────
                    Button {
                        userData.unlockBadge(id: error.id)
                        dismiss()
                    } label: {
                        Text("Visualize Concept")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: Color.accentColor.opacity(0.3), radius: 10, y: 5)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 32)
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Concept")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                userData.unlockQuiz(for: error.category)
            }
        }
    }
}

private struct SectionBlock: View {
    let title: String
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // Section title only — no icon
            Text(title)
                .font(.title2.bold())
                .foregroundStyle(.primary)

            // Bullet list
            VStack(alignment: .leading, spacing: 10) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Text("•")
                            .font(.body)
                            .foregroundStyle(Color.accentColor)
                            .padding(.top, 1)

                        Text(item)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .lineSpacing(1)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }
}
