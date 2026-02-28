//
//  LoginRequest.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct LoginRequest: Encodable {
    let email: String
    let password: String
}
