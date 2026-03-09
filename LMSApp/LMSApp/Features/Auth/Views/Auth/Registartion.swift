//
//  Registartion.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import Foundation
import SwiftUI

struct RegistrationView: View {
    let onBackToLogin: () -> Void
    
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var isPasswordEmpty: Bool = false
    @State private var isEmailEmpty: Bool = false
    @State private var isNameEmpty: Bool = false
    @State private var isConfirmPasswordEmpty: Bool = false
    @EnvironmentObject var bannerCenter: BannerCenter
    
    @StateObject private var viewModel: RegistrationViewModel = RegistrationViewModel()
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Button(action: {
                        onBackToLogin()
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
                    Text("Sign Up")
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
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.system(size: 16,weight: .semibold))
                            .foregroundColor(Color.black)
                        
                        TextField("Enter Your Full Name", text: $viewModel.name)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(isNameEmpty ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                            )
                            .onChange(of: viewModel.name) {
                                isNameEmpty = viewModel.name.isEmpty
                            }
                        
                        if isNameEmpty {
                            Text("Please enter name")
                                .font(.system(size: 12))
                                .foregroundColor(Color.red)
                        }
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
                                    .stroke((viewModel.shouldShowEmailError(viewModel.email) || isEmailEmpty) ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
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
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.system(size: 16,weight: .semibold))
                            .foregroundColor(Color.black)
                        
                        HStack {
                            Group {
                                if isPasswordVisible {
                                    TextField("Enter Your Password", text: $viewModel.password)
                                } else {
                                    SecureField("Enter Your Password", text: $viewModel.password).textContentType(.oneTimeCode)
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
                                .stroke(isPasswordEmpty || (viewModel.passwordErrorMessage(viewModel.password) != nil) ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                        )
                        
                        if let message = viewModel.passwordErrorMessage(viewModel.password) {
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
                    .onChange(of: viewModel.password) {
                        isPasswordEmpty = viewModel.password.isEmpty
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirm Password")
                            .font(.system(size: 16,weight: .semibold))
                            .foregroundColor(Color.black)
                        
                        HStack {
                            Group {
                                if isConfirmPasswordVisible {
                                    TextField("Confirm Your Password", text: $viewModel.confirmPassword)
                                } else {
                                    SecureField("Confirm Your Password", text: $viewModel.confirmPassword).textContentType(.oneTimeCode)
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
                                .stroke(isConfirmPasswordEmpty || viewModel.shouldShowConfirmPasswordError(viewModel.password, viewModel.confirmPassword) ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                        )
                        
                        if viewModel.shouldShowConfirmPasswordError(viewModel.password, viewModel.confirmPassword) {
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
                    .onChange(of: viewModel.confirmPassword) {
                        isConfirmPasswordEmpty = viewModel.confirmPassword.isEmpty
                    }
                    
                    
                    Button ( action: {
                        if viewModel.isRegistrationButtonEnabled {
                            Task {
                                await viewModel.register()
                                if viewModel.didRegisterSuccessfully {
                                    onBackToLogin()
                                }
                            }
                        } else {
                            isEmailEmpty = viewModel.email.isEmpty
                            isPasswordEmpty = viewModel.password.isEmpty
                            isNameEmpty = viewModel.name.isEmpty
                            isConfirmPasswordEmpty = viewModel.confirmPassword.isEmpty
                        }
                    }) {
                        Text("Create Account")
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
                    
                    HStack(spacing: 12) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.9))
                            .frame(height: 1)
                        Text("Or Continue With")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.gray)
                        Rectangle()
                            .fill(Color.gray.opacity(0.9))
                            .frame(height: 1)
                    }
                    .padding(.top, 16)
                    
                    Button ( action: {
                        
                    }) {
                        HStack {
                            Spacer()
                            Image(systemName: "globe")
                                .foregroundColor(.black)
                            Text("Continue with Google")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.black)
                            Spacer()
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(white: 0.7), lineWidth: 1)
                                .background(Color.white.cornerRadius(12))
                        )
                    }
                    .padding(.top, 16)
                    
                    Button ( action: {
                        
                    }) {
                        HStack {
                            Spacer()
                            Image(systemName: "apple.logo")
                                .foregroundColor(.black)
                            Text("Continue with Apple")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.black)
                            Spacer()
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(white: 0.7), lineWidth: 1)
                                .background(Color.white.cornerRadius(12))
                        )
                    }
                    
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                        Button(action: {
                            onBackToLogin()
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
                ArcLoader().allowsHitTesting(true)
            }
        }
        .onAppear {
            viewModel.bannerCenter = bannerCenter
            bannerCenter.consumePendingIfAny() }
    }
}

#Preview {
    RegistrationView(onBackToLogin: {}).environmentObject(BannerCenter())
}
