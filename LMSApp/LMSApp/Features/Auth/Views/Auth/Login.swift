//
//  Login.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import SwiftUI

struct LoginView: View {
    
    @State private var isPasswordVisible: Bool = false
    @State private var isPasswordEmpty: Bool = false
    @State private var isEmailEmpty: Bool = false
    
    @StateObject private var viewModel = LoginViewModel()
    @EnvironmentObject var bannerCenter: BannerCenter
    
    let onSignUp: () -> Void
    let onForgotPassword: () -> Void
    
    var body: some View {
        ZStack {
            
            ScrollView(showsIndicators: false) {
                VStack (spacing: 24) {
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
                    
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 72, height: 72)
                        .overlay {
                            Image(systemName: "graduationcap.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color.orange)
                        }
                        .padding(.top, 24)
                }
                
                VStack {
                    Text("Welcome")
                        .font(.system(size: 28))
                        .foregroundColor(Color.black)
                    
                    Text("Log in to your LMS Account")
                        .font(.system(size: 12))
                        .foregroundColor(Color.gray)
                }
                .multilineTextAlignment(.center)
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
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(.system(size: 16,weight: .semibold))
                        .foregroundColor(Color.black)
                    
                    HStack {
                        Group {
                            if isPasswordVisible {
                                TextField("Enter your password", text: $viewModel.password)
                            } else {
                                SecureField("Enter your password", text: $viewModel.password)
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
                            .stroke(isPasswordEmpty ? Color.red.opacity(0.7) :Color(white: 0.7), lineWidth: 1)
                    )
                    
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
                
                HStack  {
                    Spacer()
                    Button ( action: {
                        onForgotPassword()
                    }) {
                        Text("Forgot Password?")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.blue)
                    }
                }
                .padding(.top, 3)
                
                
                Button ( action: {
                    if viewModel.isLoginButtonEnabled {
                        Task {
                            await viewModel.login()
                            if viewModel.didLoginSuccessfully {
                                print("login wonderfully")
                            }
                        }
                    } else {
                        isEmailEmpty = viewModel.email.isEmpty
                        isPasswordEmpty = viewModel.password.isEmpty
                    }
                }) {
                    Text("Sign In")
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
                    Text("Don't have an account?")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    Button(action: {
                        onSignUp()
                    }) {
                        Text("Sign Up")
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
            
            if viewModel.isLoading {
                ArcLoader()
                    .allowsHitTesting(true)
            }
        }
        .onAppear {
            viewModel.bannerCenter = bannerCenter
            bannerCenter.consumePendingIfAny() }
    }
}

#Preview {
    LoginView(onSignUp: {}, onForgotPassword: {}).environmentObject(BannerCenter())
}
