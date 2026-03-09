//
//  APIError.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation
import SwiftUI

// Backend error payload
struct ErrorEnvelope: Decodable {
    let message: String?
    let code: String?
    let status: Int?
    let timestamp: String?
}

struct APIError: Error {
    let statusCode: Int?
    let message: String?
    let code: String?
    let data: Data?

    var localizedDescription: String { message ?? "Something went wrong" }
}
