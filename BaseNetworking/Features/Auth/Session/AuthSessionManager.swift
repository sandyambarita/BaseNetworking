//
//  AuthSessionManager.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 01/12/26.
//

import Foundation

protocol AuthSessionManaging: Sendable {
    func validateSession() async throws -> Bool
    func logout()
}

struct AuthSessionManager: AuthSessionManaging {
    private let tokenStorage: any AuthTokenStorage
    private let userService: any UserService
    private let refreshService: any AuthRefreshService

    init(
        tokenStorage: any AuthTokenStorage = KeychainAuthTokenStorage(),
        userService: any UserService = DefaultUserService(),
        refreshService: any AuthRefreshService = DefaultAuthRefreshService()
    ) {
        self.tokenStorage = tokenStorage
        self.userService = userService
        self.refreshService = refreshService
    }

    func validateSession() async throws -> Bool {
        guard let tokens = tokenStorage.loadTokens() else {
            return false
        }

        do {
            _ = try await userService.fetchUser(token: tokens.accessToken)
            return true
        } catch APIError.unauthorized {
            do {
                let refreshedTokens = try await refreshService.refreshToken(refreshToken: tokens.refreshToken)
                try tokenStorage.save(tokens: refreshedTokens)
                return true
            } catch {
                tokenStorage.clearTokens()
                throw error
            }
        }
    }

    func logout() {
        tokenStorage.clearTokens()
    }
}
