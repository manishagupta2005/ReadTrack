//
//  SignupView.swift
//  DevDen
//
//  Created by Manisha on 28/02/26.
//

import SwiftUI

struct SignupView: View {
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    HStack {
                        Spacer()
                        Button("Skip") { }
                            .foregroundColor(.orange)
                    }
                    
                    Text("Create your account")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    
                    Text("Email or Username")
                        .foregroundColor(.primary)
                    
                    TextField("Enter Email or Username", text: $email)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .frame(height: 56)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(30)
                    
                    
                    passwordField("Create password", $password, $showPassword)
                    passwordField("Confirm password", $confirmPassword, $showConfirmPassword)
                    
                    
                    Button { } label: {
                        Text("Create Account")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.orange)
                            .cornerRadius(30)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    SignupView()
}
