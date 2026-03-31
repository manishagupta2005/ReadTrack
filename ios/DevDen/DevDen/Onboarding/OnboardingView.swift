//
//  Canvs.swift
//  DevDen
//
//  Created by Admin on 18/03/26.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage("hasOnboardingCompleted") var hasOnboardingCompleted = false
    
    let images     = ["Canvas", "Community", "Resource", "AI"]
        let titles     = ["Think Build Understand", "Learn Together", "Find Your Learning Path", "Expand Your Understanding"]
        let subtitles  = [
            "Make complex thinking feel simple.",
            "Learn with others, right where ideas grow.",
            "Follow a path built for real understanding.",
            "Get help without breaking your flow."
        ]
    var totalPages: Int { images.count }
    
    var body: some View {
        VStack{
            TabView(selection: $currentPage) {
                ForEach(0..<totalPages, id: \.self) { index in
                    VStack(alignment: .center, spacing: 12) {
                        Spacer()
                        
                        Text(titles[index])
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        
                        Text(subtitles[index])
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .lineSpacing(4)
                            .multilineTextAlignment(.center)
                        
                        Image(images[index])
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 360)
                            .clipped()
                        
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            VStack(spacing: 20) {
                HStack(spacing: 8) {
                    ForEach(0..<totalPages, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.primary : Color.secondary.opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(duration: 0.4), value: currentPage)
                    }
                }

                if currentPage == totalPages - 1 {
                    Button {
                        withAnimation {
                            hasOnboardingCompleted = true
                        }
                    } label: {
                        Text("Get Started")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.primary, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(Color(uiColor: .systemBackground))
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Color.clear
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .padding(.top, 16)
            .animation(.spring(duration: 0.4), value: currentPage)
        }
    }
}

#Preview {
    OnboardingView()
}
