//
//  KeyChainManager.swift
//  LMSApp
//
//  Created by Ishika Thakur on 28/02/26.
//

import Foundation
import Security

final class KeychainManager {
    static let shared = KeychainManager()
    
    private let accessTokenKey = "com.lms.accessToken"
    private let refreshTokenKey = "com.lms.refreshToken"
    
    func saveTokens(accessToken: String, refreshToken: String) throws {
        try save(key: accessTokenKey, value: accessToken)
        try save(key: refreshTokenKey, value: refreshToken)
    }
    
    func getAccessToken() -> String? { get(key: accessTokenKey) }
    func getRefreshToken() -> String? { get(key: refreshTokenKey) }
    
    func clearTokens() throws {
        try delete(key: accessTokenKey)
        try delete(key: refreshTokenKey)
    }
    
    private func save(key: String, value: String) throws {
        guard let data = value.data(using: .utf8) else { return }
        try delete(key: key)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw KeychainError.saveFailed }
    }
    
    private func get(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    private func delete(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}

enum KeychainError: Error {
    case saveFailed
}
