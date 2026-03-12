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
    
    @Published var resendCooldownSeconds: Int = 0
    
    private var resendTimerTask: Task<Void, Never>?
    
    @Published var didVerifySuccessfully: Bool = false
    @Published var bannerCenter: BannerCenter?
    
    var canResendOtp: Bool { resendCooldownSeconds == 0 && !isLoading }
    
    private let authAPI = AuthAPI()
    private let keychain = KeychainManager.shared
    
    var shouldShowOtpLengthError: Bool {
        let digits = otp.filter { $0.isNumber }
        return !digits.isEmpty && digits.count != 6
    }
    
    var isVerifyEnabled: Bool {
        otp.filter { $0.isNumber }.count == 6 && !isLoading
    }
    
    func otpDigit(at index: Int) -> String {
        guard index < otp.count else { return "" }
        return String(otp[otp.index(otp.startIndex, offsetBy: index)])
    }
    
    func resendOtp() async {
        guard canResendOtp else { return }
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmedEmail.isEmpty else {
            errorMessage = "Please enter your email"
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            // Reuse your backend endpoint that sends OTP (forgot-password)
            _ = try await authAPI.forgotPassword(email: trimmedEmail)
            startResendCooldown(seconds: 60) // 2 minutes
            if let bannerCenter = bannerCenter {
                bannerCenter.show(SuccessBanners.otpSent)
            }
        }  catch {
            let mapper = APIErrorBanner()
            let result = mapper.mapToBanner(error)
            errorMessage = result.title
            if let bannerCenter = bannerCenter {
                bannerCenter.show(result)
            }
        }
    }
    func startResendCooldown(seconds: Int) {
        resendTimerTask?.cancel()
        resendCooldownSeconds = seconds
        resendTimerTask = Task { @MainActor in
            while resendCooldownSeconds > 0 && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                resendCooldownSeconds -= 1
            }
        }
    }
    func stopResendTimer() {
        resendTimerTask?.cancel()
        resendTimerTask = nil
    }
    var resendLabel: String = "Resend OTP"
//    {
//        guard resendCooldownSeconds > 0 else { return "Resend OTP" }
//        let m = resendCooldownSeconds / 60
//        let s = resendCooldownSeconds % 60
//        return String(format: "Resend in %d:%02d", m, s)
//    }
    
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
