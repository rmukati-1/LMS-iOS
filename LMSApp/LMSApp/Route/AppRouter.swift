//
//  AppRouter.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import SwiftUI

final class AppRouter: ObservableObject {
    @Published var currentRoute: AppRoute = .auth
    
    func showMain() {
        currentRoute = .main
    }
    
    func showAuth() {
        currentRoute = .auth
    }
}
