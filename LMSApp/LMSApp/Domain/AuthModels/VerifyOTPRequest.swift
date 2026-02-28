//
//  VerifyOTPRequest.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct VerifyOtpRequest: Encodable {
    let email: String
    let otp: String
}
