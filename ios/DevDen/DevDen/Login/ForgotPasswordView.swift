//
//  ForgotPasswordView.swift
//  DevDen
//
//  Created by Manisha on 28/02/26.
//

import SwiftUI

struct ForgotPasswordView: View {
    
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.orange)
                }
                
                
                Text("Forgot Password")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
                
                
                TextField("Enter your email id", text: $email)
                    .padding(.horizontal, 20)
                    .frame(height: 56)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(30)
                
                
                NavigationLink {
                    CreateNewPasswordView()
                } label: {
                    Text("Send Reset Link")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.orange)
                        .cornerRadius(30)
                }
                
                Spacer()
            }
            .padding(24)
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
    }
}
