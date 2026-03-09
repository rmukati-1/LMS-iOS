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
    @Published var newConfirmPassword: String = ""
    @Published var resetToken: String = ""
    
    @Published var didVerifySuccessfully: Bool = false
    @Published var bannerCenter: BannerCenter?
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    var isResetPasswordButtonEnabled: Bool {
        isPasswordValid(newPassword) && isPasswordEqualToConfirmPassword(newPassword, newConfirmPassword) && !isLoading
    }
    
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
                if let bannerCenter = bannerCenter {
                    bannerCenter.showAfterNavigation(SuccessBanners.passwordReset)
                }
            } catch {
                let mapper = APIErrorBanner()
                let result = mapper.mapToBanner(error)
                errorMessage = result.title
                if let bannerCenter = bannerCenter {
                    bannerCenter.show(result)
                }
            }
        }
        
        func clearError() {
            errorMessage = nil
        }
}
