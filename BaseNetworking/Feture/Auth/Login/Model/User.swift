//
//  Login.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

struct User: Codable, Identifiable {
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
