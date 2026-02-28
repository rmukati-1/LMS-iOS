//
//  RegistrationRequest.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct RegisterRequest: Encodable {
    let name: String
    let email: String
    let password: String
}
