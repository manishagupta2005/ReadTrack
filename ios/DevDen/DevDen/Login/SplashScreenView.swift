//
//  SplashScreenView.swift
//  DevDen
//
//  Created by Manisha on 28/02/26.
//

import SwiftUI

struct SplashScreenView: View {
    
    @State private var navigate = false
    
    var body: some View {
        ZStack {
            
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                
                Text("DevDen")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                ZStack {
                    Rectangle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 170, height: 1)
                    
                    Rectangle()
                        .fill(Color.orange)
                        .frame(width: 60, height: 1)
                }
                
                Text("Explain ideas. Together.")
                    .font(.subheadline)
                    .foregroundColor(.white)
            }
        }
        
        // MARK: Auto Navigate
        
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                navigate = true
            }
        }
        
        // MARK: Navigation
        
        .navigationDestination(isPresented: $navigate) {
            LoginView()
        }
    }
}

#Preview {
    NavigationStack {
        SplashScreenView()
    }
}

