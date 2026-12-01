//
//  LoginEndpoint.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//
import Foundation

struct LoginRequest: Encodable, Sendable {
    let username: String
    let password: String

    init(username: String, password: String) {
        self.username = username
        self.password = password
    }
}

struct LoginEndpoint: Endpoint {
    typealias Response = User

    let path: String = "/auth/login"
    let method: HTTPMethod = .post
    let headers: [String: String] = [
        "Content-Type": "application/json"
    ]
    let body: (any Encodable & Sendable)?

    init(request: LoginRequest) {
        self.body = request
    }

}
