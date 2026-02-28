//
//  LoginResponse.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct LoginResponse: Decodable {
    let email: String
    let accessToken: String
    let refreshToken: String
    let name: String
    let role: String
    let userId: Int64
    let expiresInSeconds: Int
}
