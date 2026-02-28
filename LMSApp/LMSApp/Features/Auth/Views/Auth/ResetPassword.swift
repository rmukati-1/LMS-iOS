//
//  ResetPassword.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import Foundation
import SwiftUI

struct ResetPasswordView: View {
    
    let resetToken: String
    let onBack: () -> Void
    let onPasswordResetSuccess: () -> Void
    
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    
    @StateObject private var viewMdoel: ResetPasswordViewModel = ResetPasswordViewModel()
    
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
            Text("Reset Password")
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
            VStack (spacing: 24) {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 72, height: 72)
                    .overlay {
                        Image(systemName: "lock.rotation")
                            .font(.system(size: 32))
                            .foregroundColor(Color.blue)
                    }
                    .padding(.top, 24)
            }
            
            VStack {
                Text("Create New Password")
                    .font(.system(size: 24))
                    .foregroundColor(Color.black)
                    .padding(.bottom, 4)
                Text("Your new password must be unique and different from your previous password for security")
                    .font(.system(size: 18))
                    .foregroundColor(Color.gray)
            }
            .multilineTextAlignment(.center)
            .padding(.top, 2)
        
            VStack(alignment: .leading, spacing: 8) {
                Text("New Password")
                    .font(.system(size: 16,weight: .semibold))
                    .foregroundColor(Color.black)
                
                HStack {
                    Group {
                        if isPasswordVisible {
                            TextField("Enter Your Password", text: $password)
                        } else {
                            SecureField("Enter Your Password", text: $password)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    
                    Button(action: {isPasswordVisible.toggle()
                    }) {
                        Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(white: 0.7), lineWidth: 1)
                )
    
            }
            .padding(.top, 16)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Confirm New Password")
                    .font(.system(size: 16,weight: .semibold))
                    .foregroundColor(Color.black)
                
                HStack {
                    Group {
                        if isPasswordVisible {
                            TextField("Confirm Your Password", text: $password)
                        } else {
                            SecureField("Confirm Your Password", text: $password)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    
                    Button(action: {isPasswordVisible.toggle()
                    }) {
                        Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(white: 0.7), lineWidth: 1)
                )
    
            }
            .padding(.top, 16)
            
            
            Button ( action: {
                viewMdoel.resetToken = resetToken
                viewMdoel.newPassword = password
                Task {
                    await viewMdoel.resetPasswordRequest()
                    if viewMdoel.didVerifySuccessfully {
                        onPasswordResetSuccess()
                    }
                }
            }) {
                Text("Reset Password")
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
            
            Spacer(minLength: 16)
        }
        .padding(.horizontal, 12)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }
}

#Preview {
    ResetPasswordView(resetToken: "", onBack: {}, onPasswordResetSuccess: {})
}


