//
//  AuthFlowVIew.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import SwiftUI

struct AuthFlowView: View {
    @StateObject private var coordinator = AuthCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            LoginView(
                onSignUp: { coordinator.push(.signup) },
                onForgotPassword: { coordinator.push(.forgotPassword) }
            )
            .navigationBarBackButtonHidden(true)
            .navigationDestination(for: AuthRoute.self) { route in
                switch route {
                case .login:
                    LoginView( onSignUp: { coordinator.push(.signup) },
                               onForgotPassword: { coordinator.push(.forgotPassword) }).navigationBarBackButtonHidden(true)
                    
                case .signup:
                    RegistrationView(onBackToLogin: { coordinator.pop() }).navigationBarBackButtonHidden(true)

                case .forgotPassword:
                    ForgetPasswordView(
                        onBack: { coordinator.pop() },
                        onOTPSent: { emailAddress in coordinator.push(.otpVerification(emailAddress: emailAddress)) },
                        onLogin: {coordinator.popToRoot()}
                        
                    ).navigationBarBackButtonHidden(true)

                case .otpVerification(let emailAddress):
                    OTPVerification(
                        emailAddress: emailAddress,
                        onBack: { coordinator.pop() },
                        onVerified: { resetToken in coordinator.push(.resetPassword(resetToken: resetToken)) }
                    ).navigationBarBackButtonHidden(true)

                case .resetPassword(let resetToken):
                    ResetPasswordView(
                       resetToken: resetToken,
                       onBack: { coordinator.popToRoot() },
                       onPasswordResetSuccess: {
                            // After success, go back to Login
                           coordinator.popToRoot()
                       }
                    ).navigationBarBackButtonHidden(true)
                }
            }
        }
    }
}
