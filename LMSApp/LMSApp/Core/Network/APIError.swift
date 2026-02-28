//
//  APIError.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

struct APIError: Error {
    let statusCode: Int?
    let message: String?
    let data: Data?
    
    var localizedDescription: String {
        message ?? "Something went wrong"
    }
}
