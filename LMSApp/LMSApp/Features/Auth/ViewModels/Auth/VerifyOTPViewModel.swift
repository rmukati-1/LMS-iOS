//
//  VerifyOTPViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//


import Foundation

@MainActor
final class VerifyOTPViewModel: AuthViewModel {
    
    @Published var otp: String = ""
    @Published var email: String = ""
    @Published var resetToken: String = ""
    
    @Published var didVerifySuccessfully: Bool = false
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    func verifyOTP() async {
            errorMessage = nil
        
            guard !email.isEmpty else {
                errorMessage = "Please enter your email"
                return
            }
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                let response = try await authAPI.verifyOtp(email: email, otp: otp)
                resetToken = response.resetToken
                didVerifySuccessfully = true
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
