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
    @Published var bannerCenter: BannerCenter?
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    var isForgotButtonEnabled: Bool {
        isValidEmail(email.trimmingCharacters(in: .whitespaces)) && !isLoading
    }
    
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
                _ = try await authAPI.forgotPassword(email: trimmedEmail)
                didForgotPasswordSuccessfully = true
                if let bannerCenter = bannerCenter {
                    bannerCenter.showAfterNavigation(SuccessBanners.otpSent)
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

