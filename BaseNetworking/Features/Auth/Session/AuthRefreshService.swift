//
//  AuthRefreshService.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 28/11/26.
//

import Foundation

protocol AuthRefreshService: Sendable {
    func refreshToken(refreshToken: String) async throws -> AuthTokens
}

struct DefaultAuthRefreshService: AuthRefreshService {
    private let client: any HTTPClient

    init(client: any HTTPClient = APIClient()) {
        self.client = client
    }

    func refreshToken(refreshToken: String) async throws -> AuthTokens {
        let endpoint = RefreshTokenEndpoint(refreshToken: refreshToken)
        return try await client.fetch(endpoint: endpoint)
    }
}

#if DEBUG
struct MockAuthRefreshService: AuthRefreshService {
    let result: Result<AuthTokens, Error>

    init(tokens: AuthTokens = AuthTokens(
        accessToken: User.example.accessToken,
        refreshToken: User.example.refreshToken
    )) {
        self.result = .success(tokens)
    }

    init(error: Error) {
        self.result = .failure(error)
    }

    func refreshToken(refreshToken: String) async throws -> AuthTokens {
        try result.get()
    }
}
#endif
