//
//  ForgetPasswordViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

@MainActor
final class ForgetPasswordViewModel: AuthViewModel {
    
    @Published var email: String = ""
    
    @Published var didForgotPasswordSuccessfully: Bool = false
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    func forgotPasswordRequest() async {
            errorMessage = nil
            
            guard !email.trimmingCharacters(in: .whitespaces).isEmpty else {
                errorMessage = "Please enter your email"
                return
            }
            
            let trimmedEmail = email.trimmingCharacters(in: .whitespaces).lowercased()
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                let response = try await authAPI.forgotPassword(email: trimmedEmail)
                didForgotPasswordSuccessfully = true
            } catch let error as APIError {
                errorMessage = error.message ?? error.localizedDescription
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        
        func clearError() {
            errorMessage = nil
        }
}

