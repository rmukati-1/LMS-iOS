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
    
    @State private var isPasswordVisible: Bool = false
    @State private var isPasswordEmpty: Bool = false
    @State private var isConfirmPasswordEmpty: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var isPresented: Bool = false
    @EnvironmentObject var bannerCenter: BannerCenter
    
    @StateObject private var viewModel: ResetPasswordViewModel = ResetPasswordViewModel()
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Button(action: {
                        isPresented = true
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
                    if let banner = bannerCenter.current {
                        BannerView(
                            type: banner.type,
                            title: banner.title,
                            subtitle: banner.subtitle,
                            autoDismissSeconds: banner.autoDismissSeconds,
                            onDismiss: { bannerCenter.dismiss() }
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .zIndex(10)
                    }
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
                                    TextField("Enter Your Password", text: $viewModel.newPassword)
                                } else {
                                    SecureField("Enter Your Password", text: $viewModel.newPassword).textContentType(.oneTimeCode)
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
                                .stroke(isPasswordEmpty || (viewModel.passwordErrorMessage(viewModel.newPassword) != nil) ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                        )
                        
                        if let message = viewModel.passwordErrorMessage(viewModel.newPassword) {
                            Text(message)
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
                        
                        if isPasswordEmpty {
                            Text("Please enter Password")
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
                        
                    }
                    .padding(.top, 16)
                    .onChange(of: viewModel.newPassword) {
                        isPasswordEmpty = viewModel.newPassword.isEmpty
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirm New Password")
                            .font(.system(size: 16,weight: .semibold))
                            .foregroundColor(Color.black)
                        
                        HStack {
                            Group {
                                if isConfirmPasswordVisible {
                                    TextField("Confirm Your Password", text: $viewModel.newConfirmPassword)
                                } else {
                                    SecureField("Confirm Your Password", text: $viewModel.newConfirmPassword).textContentType(.oneTimeCode)
                                }
                            }
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            
                            Button(action: {isConfirmPasswordVisible.toggle()
                            }) {
                                Image(systemName: isConfirmPasswordVisible ? "eye.slash" : "eye")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isConfirmPasswordEmpty || viewModel.shouldShowConfirmPasswordError(viewModel.newPassword, viewModel.newConfirmPassword) ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                        )
                        
                        if viewModel.shouldShowConfirmPasswordError(viewModel.newPassword, viewModel.newConfirmPassword) {
                            Text("Password and ConfirmPassword is not matching")
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
                        
                        if isConfirmPasswordEmpty {
                            Text("Please enter Password")
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
                        
                    }
                    .padding(.top, 16)
                    .onChange(of: viewModel.newConfirmPassword) {
                        isConfirmPasswordEmpty = viewModel.newConfirmPassword.isEmpty
                    }
                    
                    
                    Button ( action: {
                        viewModel.resetToken = resetToken
                        if viewModel.isResetPasswordButtonEnabled {
                            Task {
                                await viewModel.resetPasswordRequest()
                                if viewModel.didVerifySuccessfully {
                                    onPasswordResetSuccess()
                                }
                            }
                        } else {
                            isPasswordEmpty = viewModel.newPassword.isEmpty
                            isConfirmPasswordEmpty = viewModel.newConfirmPassword.isEmpty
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
            }
            
            if viewModel.isLoading {
                ArcLoader()
                    .allowsHitTesting(true)
            }
            
            if isPresented {
                BottomDrawerView(isPresented: $isPresented, heading: "Are you sure you want to exit?", whiteButtonTitle: "No", blueButtonTitle: "Yes", onWhiteTap: {
                    isPresented = false
                }, onBlueTap: {
                    onBack()
                })
            }
        }.onAppear {
            viewModel.bannerCenter = bannerCenter
            bannerCenter.consumePendingIfAny() }
    }
}

#Preview {
    ResetPasswordView(resetToken: "", onBack: {}, onPasswordResetSuccess: {}).environmentObject(BannerCenter())
}


