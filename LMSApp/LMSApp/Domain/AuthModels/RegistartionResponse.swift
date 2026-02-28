//
//  RegistartionResponse.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct RegisterResponse: Decodable {
    let id: Int64
    let name: String
    let email: String
    let role: String
}
