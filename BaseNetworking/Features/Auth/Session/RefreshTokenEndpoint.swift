//
//  RefreshTokenEndpoint.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 28/11/26.
//

import Foundation

struct RefreshTokenRequest: Encodable, Sendable {
    let refreshToken: String
}

struct RefreshTokenEndpoint: Endpoint {
    typealias Response = AuthTokens

    let path: String = "/auth/refresh"
    let method: HTTPMethod = .post
    let headers: [String: String] = [
        "Content-Type": "application/json"
    ]
    let body: (any Encodable & Sendable)?

    init(refreshToken: String) {
        self.body = RefreshTokenRequest(refreshToken: refreshToken)
    }
}
