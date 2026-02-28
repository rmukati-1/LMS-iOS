//
//  APIConfig.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

enum APIConfig {
    static let baseURL = "http://localhost:8080/api/v1"
    
    static var authBaseURL: String { baseURL + "/auth" }
}
