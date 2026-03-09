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
    
    @State private var isEmailEmpty: Bool = false
    @EnvironmentObject var bannerCenter: BannerCenter
    
    @StateObject private var viewModel: ForgetPasswordViewModel = ForgetPasswordViewModel()
    
    var body: some View {
        ZStack {
            VStack {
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
                        
                        TextField("name@example.com", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke( (viewModel.shouldShowEmailError(viewModel.email) || isEmailEmpty) ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                            )
                            .onChange(of: viewModel.email) {
                                isEmailEmpty = viewModel.email.isEmpty
                            }
                        
                        if viewModel.shouldShowEmailError(viewModel.email) {
                            Text("Please enter valid email")
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
                        
                        if isEmailEmpty {
                            Text("Please enter email")
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
                        
                    }
                    .padding(.top, 16)
                    
                    Button ( action: {
                        if viewModel.isForgotButtonEnabled {
                            Task {
                                await viewModel.forgotPasswordRequest()
                                if viewModel.didForgotPasswordSuccessfully {
                                    onOTPSent(viewModel.email)
                                }
                            }
                        } else {
                            isEmailEmpty = viewModel.email.isEmpty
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
            }
            
            if viewModel.isLoading {
                ArcLoader()
                    .allowsHitTesting(true)
            }
        }.onAppear {
            viewModel.bannerCenter = bannerCenter
            bannerCenter.consumePendingIfAny() }
    }
}

#Preview {
    ForgetPasswordView(onBack: {}, onOTPSent: {_ in }, onLogin: {}).environmentObject(BannerCenter())
}

