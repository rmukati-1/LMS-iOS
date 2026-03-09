//
//  AuthViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import Foundation

@MainActor
class AuthViewModel: ObservableObject  {
    
    @Published var isLoading: Bool = false
    var errorMessage: String?
    
    func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        let pattern = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{1,}$"#
        return trimmed.range(of: pattern, options: .regularExpression) != nil
    }
    
    func shouldShowEmailError(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        return !trimmed.isEmpty && !isValidEmail(trimmed)
    }
    
    /// Returns the password validation error message, or nil if valid. Use this in the view to show errors—no side effects.
    func passwordErrorMessage(_ password: String) -> String? {
        guard !password.isEmpty else { return nil }
        if password.count < 8 {
            return "Password length should be greater than or equal to 8"
        }
        if !password.contains(where: { $0.isUppercase }) {
            return "Password should contain one uppercase letter"
        }
        if !password.contains(where: { $0.isLowercase }) {
            return "Password should contain one lowercase letter"
        }
        if !password.contains(where: { $0.isWholeNumber }) {
            return "Password should contain one number"
        }
        let special = CharacterSet.punctuationCharacters
            .union(CharacterSet.symbols)
            .union(CharacterSet(charactersIn: "@#$%^&*"))
        if !password.unicodeScalars.contains(where: { special.contains($0) }) {
            return "Password should contain one special symbol"
        }
        return nil
    }

    func shouldShowPasswordError(_ password: String) -> Bool {
        passwordErrorMessage(password) != nil
    }
    
    func isPasswordValid(_ password: String) -> Bool {
        return !password.isEmpty && !shouldShowPasswordError(password)
    }
    
    func isPasswordEqualToConfirmPassword(_ password: String, _ confirmPassword: String) -> Bool {
        return password == confirmPassword
    }
    
    func shouldShowConfirmPasswordError(_ password: String, _ confirmPassword: String) -> Bool {
        if !password.isEmpty && !confirmPassword.isEmpty {
            return !isPasswordEqualToConfirmPassword(password, confirmPassword)
        } else {
            return false
        }
    }
}
