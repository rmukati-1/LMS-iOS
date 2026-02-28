//
//  LogoutRequest.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct LogoutRequest: Encodable {
    let refreshToken: String
}
