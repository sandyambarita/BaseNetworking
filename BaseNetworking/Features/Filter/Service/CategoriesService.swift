//
//  CategoriesService.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation

protocol CategoriesService: Sendable {
    func fetch() async throws -> [String]
}

struct DefaultCategoriesService: CategoriesService {
    private let client: any HTTPClient

    init(client: any HTTPClient = APIClient()) {
        self.client = client
    }

    init(baseURL: URL) {
        self.client = APIClient(baseURL: baseURL)
    }

    func fetch() async throws -> [String] {
        try await client.fetch(endpoint: CategoriesEndpoint())
    }
}

#if DEBUG
struct MockCategoriesService: CategoriesService {
    let result: Result<[String], Error>

    init(categories: [String] = ["beauty", "fragrances", "furniture"]) {
        self.result = .success(categories)
    }

    init(error: Error) {
        self.result = .failure(error)
    }

    func fetch() async throws -> [String] {
        try result.get()
    }
}
#endif
