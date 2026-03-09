//
//  BannerPayLaod.swift
//  LMSApp
//
//  Created by Ishika Thakur on 09/03/26.
//

import SwiftUI

@MainActor
final class BannerCenter: ObservableObject {
    @Published var current: BannerPayload? = nil
    @Published var pendingAfterNavigation: BannerPayload? = nil

    func show(_ banner: BannerPayload) { current = banner }
    func showAfterNavigation(_ banner: BannerPayload) { pendingAfterNavigation = banner }

    func consumePendingIfAny() {
        if let b = pendingAfterNavigation {
            current = b
            pendingAfterNavigation = nil
        }
    }

    func dismiss() { current = nil }
}

