import SwiftUI

struct FactExplanationSheet: View {
    @Environment(\.dismiss) var dismiss
    let fact: CodingFact
    let onDone: () -> Void
    
    @State private var selectedOption: Int? = nil
    @State private var hasSubmitted: Bool = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    
                    // Question Section
                    VStack(spacing: 16) {
                        Text(fact.questionPrompt)
                            .font(.title3.weight(.bold))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 32)
                    
                    // Code Snippet Block
                    if let code = fact.codeSnippet {
                        VStack(alignment: .leading, spacing: 0) {
                            HStack(spacing: 6) {
                                Circle().fill(Color.red).frame(width: 10, height: 10)
                                Circle().fill(Color.orange).frame(width: 10, height: 10)
                                Circle().fill(Color.green).frame(width: 10, height: 10)
                                Spacer()
                                Text("snippet.swift")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.bottom, 12)
                            
                            Text(code)
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundColor(Color(white: 0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(white: 0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .padding(.horizontal, 20)
                    }
                    
                    // Options Section
                    VStack(spacing: 12) {
                        ForEach(fact.options.indices, id: \.self) { index in
                            Button {
                                if !hasSubmitted {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        selectedOption = index
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(fact.options[index])
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(optionTextColor(for: index))
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                    if hasSubmitted {
                                        if index == selectedOption && index == fact.correctOptionIndex {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                        } else if index == selectedOption {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.red)
                                        }
                                    } else if index == selectedOption {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.orange)
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(optionBackgroundColor(for: index))
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(optionBorderColor(for: index), lineWidth: 1)
                                )
                            }
                            .disabled(hasSubmitted)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    if hasSubmitted && selectedOption == fact.correctOptionIndex {
                        // Explanation Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("THE ANSWER")
                                .font(.caption.weight(.black))
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .tracking(1.5)
                            
                            Text(fact.detailedExplanation)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(6)
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(white: 0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                        )
                        .padding(.horizontal, 20)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    // Controls Section
                    VStack(spacing: 16) {
                        if !hasSubmitted {
                            Button {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    hasSubmitted = true
                                }
                            } label: {
                                Text("Submit Answer")
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(selectedOption != nil ? .white : .white.opacity(0.3))
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(selectedOption != nil ? Color.orange : Color.white.opacity(0.05))
                                    .clipShape(Capsule())
                            }
                            .disabled(selectedOption == nil)
                            .padding(.horizontal, 32)
                        } else {
                            Button {
                                if selectedOption == fact.correctOptionIndex {
                                    onDone()
                                } else {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        hasSubmitted = false
                                        selectedOption = nil
                                    }
                                }
                            } label: {
                                Text(selectedOption == fact.correctOptionIndex ? "Done" : "Try Again")
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.orange)
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 32)
                            .transition(.opacity)
                        }
                    }
                    .padding(.top, hasSubmitted ? 16 : 0)
                }
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Daily Challenge")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.fraction(0.95), .large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Helpers for Option Styling
    private func optionBackgroundColor(for index: Int) -> Color {
        if !hasSubmitted {
            return index == selectedOption ? Color.orange.opacity(0.15) : Color(white: 0.05)
        }
        // Post-submit logic
        if index == selectedOption && index == fact.correctOptionIndex {
            return Color.green.opacity(0.15)
        } else if index == selectedOption {
            return Color.red.opacity(0.15)
        } else {
            return Color(white: 0.05)
        }
    }
    
    private func optionTextColor(for index: Int) -> Color {
        if !hasSubmitted {
            return index == selectedOption ? .orange : .white
        }
        // Post-submit logic
        if index == selectedOption && index == fact.correctOptionIndex {
            return .green
        } else if index == selectedOption {
            return .red
        } else {
            return .white
        }
    }
    
    private func optionBorderColor(for index: Int) -> Color {
        if !hasSubmitted {
            return index == selectedOption ? .orange.opacity(0.5) : Color.white.opacity(0.05)
        }
        // Post-submit logic
        if index == selectedOption && index == fact.correctOptionIndex {
            return .green.opacity(0.5)
        } else if index == selectedOption {
            return .red.opacity(0.5)
        } else {
            return Color.white.opacity(0.05)
        }
    }
}
