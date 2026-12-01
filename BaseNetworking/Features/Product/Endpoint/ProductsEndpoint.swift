 //
//  ProductsEndpoint.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation

struct ProductsEndpoint: Endpoint {
    typealias Response = Products

    private var normalizedQuery: String? {
        guard let trimmed = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }

    var path: String {
        normalizedQuery != nil ? "/products/search" : "/products"
    }
    let method: HTTPMethod = .get

    var limit: Int
    var skip: Int
    var searchQuery: String?

    var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "skip", value: "\(skip)")
        ]

        if let query = normalizedQuery {
            items.append(URLQueryItem(name: "q", value: query))
        }

        return items
    }
}
