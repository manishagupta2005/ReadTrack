//
//  LoginView.swift
//  DevDen
//
//  Created by Manisha on 28/02/26.
//

import SwiftUI

struct LoginView: View {
    
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    Text("Login")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 20)
                    
                    
                    // Email
                    
                    Text("Email or Username")
                        .foregroundColor(.primary)
                        .font(.system(size: 16, weight: .medium))
                    
                    TextField("Enter Email or Username", text: $email)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .frame(height: 56)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(30)
                    
                    
                    // Password
                    
                    Text("Password")
                        .foregroundColor(.primary)
                        .font(.system(size: 16, weight: .medium))
                    
                    HStack {
                        Group {
                            if showPassword {
                                TextField("Enter password", text: $password)
                            } else {
                                SecureField("Enter password", text: $password)
                            }
                        }
                        .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Button {
                            showPassword.toggle()
                        } label: {
                            Image(systemName: showPassword ? "eye" : "eye.slash")
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 56)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(30)
                    
                    
                    // Forgot
                    
                    HStack {
                        Spacer()
                        
                        NavigationLink("Forgot Password?") {
                            ForgotPasswordView()
                        }
                        .foregroundColor(.orange)
                    }
                    
                    
                    // Login Button
                    
                    Button { } label: {
                        Text("Login")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.orange)
                            .cornerRadius(30)
                    }
                    
                    
                    // OR
                    
                    HStack {
                        Spacer()
                        Text("or")
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    
                    
                    // Apple
                    
                    Button { } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "applelogo")
                            Text("Sign In with Apple")
                        }
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(30)
                    }
                    
                    
                    // Google
                    
                    Button { } label: {
                        HStack(spacing: 10) {
                            Image(.google)
                                .resizable()
                                .frame(width: 20, height: 20)
                            
                            Text("Sign In with Google")
                        }
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(30)
                    }
                    
                    
                    // Signup
                    
                    HStack {
                        Spacer()
                        
                        Text("Don’t have an account?")
                            .foregroundColor(.secondary)
                        
                        NavigationLink("Sign Up") {
                            SignupView()
                        }
                        .foregroundColor(.orange)
                        
                        Spacer()
                    }
                    .font(.footnote)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    LoginView()
}

