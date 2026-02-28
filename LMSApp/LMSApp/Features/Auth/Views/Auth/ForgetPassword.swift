//
//  ForgetPassword.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import Foundation
import SwiftUI

struct ForgetPasswordView: View {
    
    let onBack: () -> Void
    let onOTPSent: (String) -> Void
    let onLogin: () -> Void
    
    @State private var email: String = ""
    
    @StateObject private var viewModel: ForgetPasswordViewModel = ForgetPasswordViewModel()
    
    var body: some View {
        HStack {
            Button(action: {
                onBack()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color(white: 0.95))
                    )
            }
            Spacer()
            Text("Forget Password")
                .font(.system(size: 24, weight: .semibold))
            Spacer()
            Color.clear.frame(width: 32, height: 32)
        }
        .padding(.horizontal)
        .padding(.top, 16)
        
        Rectangle()
            .fill(Color.gray.opacity(0.7))
            .frame(height: 1)
        
        ScrollView(showsIndicators: false) {
            
            HStack (spacing: 24) {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 72, height: 72)
                    .overlay {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 32))
                            .foregroundColor(Color.blue)
                    }
                    .padding(.top, 24)
                Spacer()
            }
            
            HStack {
                Text("Enter your email address and we'll send you a OTP")
                    .font(.system(size: 18))
                    .foregroundColor(Color.gray)
                Spacer()
            }
            .padding(.top, 16)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.system(size: 16,weight: .semibold))
                    .foregroundColor(Color.black)
                
                TextField("name@example.com", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(white: 0.7), lineWidth: 1)
                    )
            }
            .padding(.top, 16)
            
            Button ( action: {
                viewModel.email = email
                Task {
                    await viewModel.forgotPasswordRequest()
                    if viewModel.didForgotPasswordSuccessfully {
                        onOTPSent(email)
                    }
                }
            }) {
                Text("Send OTP")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.blue)
                    )
            }
            .padding(.top, 16)
            
            HStack(spacing: 4) {
                Text("Remember your password?")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                Button(action: {
                    onLogin()
                }) {
                    Text("Log In")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.blue)
                }
            }
            .padding(.top, 16)
            
            Spacer(minLength: 16)
        }
        .padding(.horizontal, 12)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }
}

#Preview {
    ForgetPasswordView(onBack: {}, onOTPSent: {_ in }, onLogin: {})
}

