//
//  AuthCoordinator.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import SwiftUI

enum AuthRoute: Hashable {
    case login
    case signup
    case forgotPassword
    case otpVerification(emailAddress: String)
    case resetPassword(resetToken: String)
}

final class AuthCoordinator: ObservableObject {
    @Published var path: [AuthRoute] = []

    func push(_ route: AuthRoute) { path.append(route) }
    func pop() { _ = path.popLast() }
    func popToRoot() { path.removeAll() }
}
