import SwiftUI

struct ContentView: View {
    @StateObject private var userData = UserData()
    @State private var showingInfo = false
    
    var body: some View {
        TabView {
            NavigationStack {
                VStack(alignment: .leading, spacing: 4) {
                    
                    // Subtitle
                    CategoryListView()
                }
                .navigationTitle("Learn")
                .navigationSubtitle("Let's understand")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingInfo = true
                        } label: {
                            Image(systemName: "info.circle")
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .tabItem {
                Label("Learn", systemImage: "book.fill")
            }
            NavigationStack {
                VStack(alignment: .leading, spacing: 4) {
                    
                    QuizHomeView()
                }
                .navigationTitle("Quiz")
                .navigationSubtitle("Test your knowledge")
                .navigationBarTitleDisplayMode(.large)
            }
            .tabItem {
                Label("Quiz", systemImage: "brain.filled.head.profile")
            }
        }
        .environmentObject(userData)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingInfo) {
            AppInfoSheet()
        }
    }
}
