//
//  Endpoint.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation

enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

protocol Endpoint: Sendable {
    associatedtype Response: Decodable & Sendable
    var path: String { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem] { get }
    var headers: [String: String] { get }
    var body: (any Encodable & Sendable)? { get }

    func makeRequest(baseURL: URL, encoder: JSONEncoder) throws -> URLRequest
    func map(_ data: Data, decoder: JSONDecoder) throws -> Response
}

extension Endpoint {
    var queryItems: [URLQueryItem] { [] }
    var headers: [String: String] { [:] }
    var body: (any Encodable & Sendable)? { nil }

    func makeRequest(baseURL: URL) throws -> URLRequest {
        try makeRequest(baseURL: baseURL, encoder: JSONEncoder())
    }

    func makeRequest(baseURL: URL, encoder: JSONEncoder) throws -> URLRequest {
        var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: true
        )
        components?.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        if let body {
            request.httpBody = try encoder.encode(body)
        }
        headers.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        return request
    }

    func map(_ data: Data) throws -> Response {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try map(data, decoder: decoder)
    }

    func map(_ data: Data, decoder: JSONDecoder) throws -> Response {
        try decoder.decode(Response.self, from: data)
    }
}
