//
//  RegistrationViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

@MainActor
final class RegistrationViewModel: AuthViewModel {
    
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var name: String = ""
    
    @Published var didRegisterSuccessfully: Bool = false
    @Published var bannerCenter: BannerCenter?
    
    
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    var isRegistrationButtonEnabled: Bool {
        isValidEmail(email.trimmingCharacters(in: .whitespaces)) && isPasswordValid(password) && isPasswordEqualToConfirmPassword(password, confirmPassword) && !isLoading
    }
    
    func register() async {
            errorMessage = nil
        
            guard !name.isEmpty else {
                errorMessage = "Please enter your name"
                return
            }
            
            guard !email.isEmpty else {
                errorMessage = "Please enter your email"
                return
            }
        
            guard !password.isEmpty else {
                errorMessage = "Please enter your password"
                return
            }
            
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                _ = try await authAPI.register(name: name, email: email, password: password)
                didRegisterSuccessfully = true
                if let bannerCenter = bannerCenter {
                    bannerCenter.showAfterNavigation(SuccessBanners.registered)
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
