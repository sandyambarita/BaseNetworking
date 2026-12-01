//
//  AuthTokenStorage.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import Foundation
import Security
import os

struct AuthTokens: Codable, Equatable, Sendable {
    let accessToken: String
    let refreshToken: String
}

enum KeychainError: Error, LocalizedError, Sendable {
    case unexpectedStatus(OSStatus)

    var errorDescription: String? {
        switch self {
        case .unexpectedStatus(let status):
            return "Failed to save authentication session (status: \(status))."
        }
    }
}

protocol AuthTokenStorage: Sendable {
    func save(tokens: AuthTokens) throws
    func loadTokens() -> AuthTokens?
    func clearTokens()
}

struct KeychainAuthTokenStorage: AuthTokenStorage {
    private let service: String
    private let account: String

    init(
        service: String = Bundle.main.bundleIdentifier ?? "com.basenetworking.auth",
        account: String = "auth_tokens"
    ) {
        self.service = service
        self.account = account
    }

    func save(tokens: AuthTokens) throws {
        let data = try JSONEncoder().encode(tokens)

        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(baseQuery as CFDictionary)

        var addQuery = baseQuery
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
    }

    func loadTokens() -> AuthTokens? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else {
            return nil
        }
        return try? JSONDecoder().decode(AuthTokens.self, from: data)
    }

    func clearTokens() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

#if DEBUG
final class InMemoryAuthTokenStorage: AuthTokenStorage {
    private let state: OSAllocatedUnfairLock<AuthTokens?>

    init(initialTokens: AuthTokens? = nil) {
        self.state = OSAllocatedUnfairLock(initialState: initialTokens)
    }

    func save(tokens: AuthTokens) throws {
        state.withLock { $0 = tokens }
    }

    func loadTokens() -> AuthTokens? {
        state.withLock { $0 }
    }

    func clearTokens() {
        state.withLock { $0 = nil }
    }
}
#endif
