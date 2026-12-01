//
//  LoginService.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import Foundation

protocol LoginService: Sendable {
    func login(username: String, password: String) async throws -> User
}

struct DefaultLoginService: LoginService {
    private let client: any HTTPClient

    init(client: any HTTPClient = APIClient()) {
        self.client = client
    }

    init(baseURL: URL) {
        self.client = APIClient(baseURL: baseURL)
    }

    func login(username: String, password: String) async throws -> User {
        let endpoint = LoginEndpoint(request: LoginRequest(username: username, password: password))
        return try await client.fetch(endpoint: endpoint)
    }
}

#if DEBUG
struct MockLoginService: LoginService {
    let result: Result<User, Error>

    init(user: User = .example) {
        self.result = .success(user)
    }

    init(error: Error) {
        self.result = .failure(error)
    }

    func login(username: String, password: String) async throws -> User {
        try result.get()
    }
}
#endif
