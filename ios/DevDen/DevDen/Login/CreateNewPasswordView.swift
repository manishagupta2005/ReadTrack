//
//  CreateNewPasswordView.swift
//  DevDen
//
//  Created by Manisha on 28/02/26.
//

import SwiftUI

struct CreateNewPasswordView: View {
    
    @Environment(\.dismiss) var dismiss
    
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    
    @State private var showNewPassword = false
    @State private var showConfirmPassword = false
    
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
                
                
                Text("Create New Password")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
                
                
                passwordField("New Password", $newPassword, $showNewPassword)
                passwordField("Confirm Password", $confirmPassword, $showConfirmPassword)
                
                
                NavigationLink {
                    LoginView()
                } label: {
                    Text("Update Password")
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
        CreateNewPasswordView()
    }
}
