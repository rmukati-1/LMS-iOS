//
//  AutAPI.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

final class AuthAPI {
    private let client = APIClient.shared
    
    func login(email: String, password: String) async throws -> LoginResponse {
        let req = LoginRequest(email: email, password: password)
        return try await client.request(method: "POST", path: "/auth/login", body: req)
    }
    
    func register(name: String, email: String, password: String) async throws -> RegisterResponse {
        let req = RegisterRequest(name: name, email: email, password: password)
        return try await client.request(method: "POST", path: "/auth/register", body: req)
    }
    
    func forgotPassword(email: String) async throws -> ForgotPasswordResponse {
        let req = ForgotPasswordRequest(email: email)
        return try await client.request(method: "POST", path: "/auth/forgot-password", body: req)
    }
    
    func verifyOtp(email: String, otp: String) async throws -> VerifyOtpResponse {
        let req = VerifyOtpRequest(email: email, otp: otp)
        return try await client.request(method: "POST", path: "/auth/verify-reset-otp", body: req)
    }
    
    func resetPassword(resetToken: String, newPassword: String) async throws -> ResetPasswordResponse {
        let req = ResetPasswordRequest(resetToken: resetToken, newPassword: newPassword)
        return try await client.request(method: "POST", path: "/auth/reset-password", body: req)
    }
    
    func refresh(refreshToken: String) async throws -> LoginResponse {
        let req = RefreshRequest(refreshToken: refreshToken)
        return try await client.request(method: "POST", path: "/auth/refresh", body: req)
    }
    
    func logout(refreshToken: String) async throws {
        let req = LogoutRequest(refreshToken: refreshToken)
        let _: EmptyResponse = try await client.request(method: "POST", path: "/auth/logout", body: req)
    }
}


