//
//  UserService.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 28/11/26.
//

import Foundation

protocol UserService: Sendable {
    func fetchUser(token: String) async throws -> User
}

struct DefaultUserService: UserService {
    private let client: any HTTPClient

    init(client: any HTTPClient = APIClient()) {
        self.client = client
    }

    func fetchUser(token: String) async throws -> User {
        let endpoint = UserEndpoint(token: token)
        return try await client.fetch(endpoint: endpoint)
    }
}

#if DEBUG
struct MockUserService: UserService {
    let result: Result<User, Error>

    init(user: User = .example) {
        self.result = .success(user)
    }

    init(error: Error) {
        self.result = .failure(error)
    }

    func fetchUser(token: String) async throws -> User {
        try result.get()
    }
}
#endif
