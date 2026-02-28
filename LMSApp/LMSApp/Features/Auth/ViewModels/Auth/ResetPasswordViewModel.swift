//
//  ResetPasswordViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

@MainActor
final class ResetPasswordViewModel: AuthViewModel {
    
    @Published var newPassword: String = ""
    @Published var resetToken: String = ""
    
    @Published var didVerifySuccessfully: Bool = false
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    func resetPasswordRequest() async {
            errorMessage = nil
        
            guard !newPassword.isEmpty else {
                errorMessage = "Please enter your newPassword"
                return
            }
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                _ = try await authAPI.resetPassword(resetToken: resetToken, newPassword: newPassword)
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
