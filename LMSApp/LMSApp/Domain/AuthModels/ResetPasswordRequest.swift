//
//  ResetPasswordRequest.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct ResetPasswordRequest: Encodable {
    let resetToken: String
    let newPassword: String
}
