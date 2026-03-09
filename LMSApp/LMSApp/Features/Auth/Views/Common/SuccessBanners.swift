//
//  SuccessBanners.swift
//  LMSApp
//
//  Created by Ishika Thakur on 09/03/26.
//

import SwiftUI

enum SuccessBanners {
    static let registered = BannerPayload(
        type: .success,
        title: "Account created successfully",
        subtitle: "Please sign in.",
        autoDismissSeconds: 3
    )

    static let passwordReset = BannerPayload(
        type: .success,
        title: "Password updated successfully",
        subtitle: "Please sign in.",
        autoDismissSeconds: 3
    )

    static let profileUpdated = BannerPayload(
        type: .success,
        title: "Profile updated successfully",
        subtitle: nil,
        autoDismissSeconds: 3
    )

    static let loggedIn = BannerPayload(
        type: .success,
        title: "Welcome back",
        subtitle: nil,
        autoDismissSeconds: 2
    )
    
    static let otpSent = BannerPayload(
        type: .success,
        title: "OTP sent",
        subtitle: "Check your email.",
        autoDismissSeconds: 3)
}
