//
//  Login.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import Foundation

struct User: Codable, Identifiable, Equatable, Sendable {
    let id: Int
    let username: String
    let email: String
    let firstName: String
    let lastName: String
    let gender: String
    let image: String
    let accessToken: String
    let refreshToken: String
}

#if DEBUG
extension User {
    static let example = User(
        id: 1,
        username: "emilys",
        email: "emily.johnson@x.dummyjson.com",
        firstName: "Emily",
        lastName: "Johnson",
        gender: "female",
        image: "https://dummyjson.com/icon/emilys/128",
        accessToken: "mock-access-token",
        refreshToken: "mock-refresh-token"
    )
}
#endif
