//
//  APIClient.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation

final class APIClient {
    static let shared = APIClient()
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
    }
    
    func request<T: Decodable>(
            method: String,
            path: String,
            body: Encodable? = nil,
            headers: [String: String] = [:]
    ) async throws -> T {
        guard let url = URL(string: APIConfig.baseURL + path) else {
            throw APIError(statusCode: nil, message: "Invalid URL", code: "INVALID_RESPONSE", data: nil)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        if let body = body {
            request.httpBody = try encoder.encode(AnyEncodable(body))
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let http = response as? HTTPURLResponse else {
                throw APIError(statusCode: nil, message: "Invalid response", code: "INVALID_RESPONSE", data: data)
            }
            
            guard (200...299).contains(http.statusCode) else {
                let env = try? decoder.decode(ErrorEnvelope.self, from: data)
                throw APIError(
                    statusCode: http.statusCode,
                    message: env?.message ?? "Request failed",
                    code: env?.code,
                    data: data
                )
            }
            
            if T.self == EmptyResponse.self {
                return EmptyResponse() as! T
            }
            return try decoder.decode(T.self, from: data)
            
        } catch let urlErr as URLError {
            throw urlErr
        }
    }
}

struct EmptyResponse: Decodable {}

private struct AnyEncodable: Encodable {
    let value: Encodable
    init(_ value: Encodable) { self.value = value }
    func encode(to encoder: Encoder) throws { try value.encode(to: encoder) }
}
