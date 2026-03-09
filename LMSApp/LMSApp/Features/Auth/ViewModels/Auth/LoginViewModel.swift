//
//  LoginViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

@MainActor
final class LoginViewModel: AuthViewModel {
    
    @Published var email: String = ""
    @Published var password: String = ""
    
    @Published var didLoginSuccessfully: Bool = false
    @Published var bannerCenter: BannerCenter?
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    var isLoginButtonEnabled: Bool {
        isValidEmail(email.trimmingCharacters(in: .whitespaces)) && !password.isEmpty && !isLoading
    }
    
    func login() async {
            errorMessage = nil
            
            guard !email.trimmingCharacters(in: .whitespaces).isEmpty else {
                errorMessage = "Please enter your email"
                return
            }
            guard !password.isEmpty else {
                errorMessage = "Please enter your password"
                return
            }
            
            let trimmedEmail = email.trimmingCharacters(in: .whitespaces).lowercased()
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                let response = try await authAPI.login(email: trimmedEmail, password: password)
                try keychain.saveTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
                didLoginSuccessfully = true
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
