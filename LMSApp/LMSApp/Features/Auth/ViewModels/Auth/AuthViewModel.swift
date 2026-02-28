//
//  AuthViewModel.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import Foundation

@MainActor
class AuthViewModel: ObservableObject  {
    
    @Published var isLoggedIn = false
    @Published var isEmailValid = false
    @Published var isPasswordValid = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
}
