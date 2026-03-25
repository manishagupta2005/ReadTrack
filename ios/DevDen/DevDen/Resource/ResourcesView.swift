import SwiftUI

struct ResourcesView: View {
    
    @State private var showArrays = false
    
    var body: some View {
        
        ScrollView {
            
            VStack(spacing: 25) {   // ✅ CENTERED
                
                // MARK: Search
                
                HStack {
                    
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    
                    TextField("Search Topics", text: .constant(""))
                        .font(.system(size: 16))
                    
                    Spacer()
                    
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .frame(height: 55)
                .glassEffect(
                    .clear.interactive(true),
                    in: RoundedRectangle(cornerRadius: 26)
                )
                
                
                // MARK: Topics
                
                VStack(spacing: 12) {
                    
                    TopicCard(
                        title: "Basics",
                        icon: "bolt.fill",
                        state: .completed
                    )
                    
                    ConnectorLine()
                    
                    
                    if showArrays {
                        
                        ExpandedArraysView()
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        
                    } else {
                        
                        TopicCard(
                            title: "Arrays I",
                            icon: "square.grid.3x2.fill",
                            state: .current
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring(
                                response: 0.4,
                                dampingFraction: 0.85
                            )) {
                                showArrays = true
                            }
                        }
                    }
                    
                    
                    ConnectorLine()
                    
                    TopicCard(
                        title: "Strings I",
                        icon: "chevron.left.forwardslash.chevron.right",
                        state: .locked
                    )
                    
                    ConnectorLine()
                    
                    TopicCard(
                        title: "HashMap",
                        icon: "tablecells.fill",
                        state: .locked
                    )
                    
                    ConnectorLine()
                    
                    TopicCard(
                        title: "Two Pointers",
                        icon: "video.fill",
                        state: .locked
                    )
                }
            }
            .padding(.horizontal, 20)   // ✅ FIXED CENTER
            .padding(.top, 10)
        }
        .navigationTitle("Resources")
        .navigationBarTitleDisplayMode(.large)
    }
}


#Preview {
    NavigationStack {
        ResourcesView()
            .environment(DataStore())
    }
}
