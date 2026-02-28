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
    
    @State private var email: String = ""
    @State private var name: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    
    @StateObject private var viewModel: RegistrationViewModel = RegistrationViewModel()
    
    var body: some View {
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
            VStack(alignment: .leading, spacing: 8) {
                Text("Full Name")
                    .font(.system(size: 16,weight: .semibold))
                    .foregroundColor(Color.black)
                
                TextField("Enter Your Full Name", text: $name)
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
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Password")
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
                Text("Confirm Password")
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
                viewModel.email = email
                viewModel.name = name
                viewModel.password = password
                Task {
                    await viewModel.register()
                    if viewModel.didRegisterSuccessfully {
                        onBackToLogin()
                    } else {
                        print(viewModel.errorMessage)
                    }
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
        .padding(.bottom, 32)
    }
}

#Preview {
    RegistrationView(onBackToLogin: {})
}
