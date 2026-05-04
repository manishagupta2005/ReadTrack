import SwiftUI

struct ErrorListView: View {
    let category: ErrorCategory
    
    var filteredErrors: [ErrorItem] {
        ErrorData.allErrors.filter { $0.category == category }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(filteredErrors.indices, id: \.self) { index in
                    let error = filteredErrors[index]
                    NavigationLink(value: error) {
                        ErrorListRowView(error: error)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if index < filteredErrors.count - 1 {
                        Divider()
                            .overlay(Color.white.opacity(0.1))
                            .padding(.horizontal, 20)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .padding(20)
        }
        .background(PremiumBackground())
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: ErrorItem.self) { error in
            ErrorDetailView(error: error)
        }
    }
}

struct ErrorListRowView: View {
    let error: ErrorItem
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: error.animationType.iconName)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(error.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(error.subheadline)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .opacity(0.8)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary.opacity(0.3))
                .font(.footnote.weight(.semibold))
        }
        .padding(20)
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        ErrorListView(category: .compileTime)
    }
}

