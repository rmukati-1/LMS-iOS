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
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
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
                let response = try await authAPI.register(name: name, email: email, password: password)
                didRegisterSuccessfully = true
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
