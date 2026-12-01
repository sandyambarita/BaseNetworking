//
//  ProductsService.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation

protocol ProductsService: Sendable {
    func fetch(skip: Int, limit: Int, searchQuery: String?) async throws -> Products
}

struct DefaultProductsService: ProductsService {
    private let client: any HTTPClient

    init(client: any HTTPClient = APIClient()) {
        self.client = client
    }

    init(baseURL: URL) {
        self.client = APIClient(baseURL: baseURL)
    }

    func fetch(skip: Int, limit: Int, searchQuery: String?) async throws -> Products {
        let endpoint = ProductsEndpoint(limit: limit, skip: skip, searchQuery: searchQuery)
        return try await client.fetch(endpoint: endpoint)
    }
}

#if DEBUG
struct MockProductsService: ProductsService {
    let error: APIError?
    let result: [Product]

    init(error: APIError? = nil, result: [Product] = [Product.example]) {
        self.error = error
        self.result = result
    }

    func fetch(skip: Int, limit: Int, searchQuery: String?) async throws -> Products {
        if let error {
            throw error
        }

        let filtered: [Product]
        if let query = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines), !query.isEmpty {
            filtered = result.filter { $0.title.localizedCaseInsensitiveContains(query) }
        } else {
            filtered = result
        }

        let start = min(skip, filtered.count)
        let end = min(start + limit, filtered.count)
        let page = Array(filtered[start..<end])

        return Products(products: page, limit: limit, skip: skip, total: filtered.count)
    }
}
#endif
