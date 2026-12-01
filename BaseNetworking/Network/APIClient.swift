//
//  APIClient.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation
import os

protocol HTTPClient: Sendable {
    func fetch<E: Endpoint>(endpoint: E) async throws -> E.Response
}

protocol RequestInterceptor: Sendable {
    func adapt(_ request: URLRequest) async throws -> URLRequest
}

struct APIClient: HTTPClient {
    static let defaultBaseURL = URL(string: "https://dummyjson.com")!
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.basenetworking",
        category: "Networking"
    )

    let baseURL: URL
    let session: URLSession
    let interceptors: [any RequestInterceptor]

    init(
        baseURL: URL = APIClient.defaultBaseURL,
        session: URLSession = .shared,
        interceptors: [any RequestInterceptor] = []
    ) {
        self.baseURL = baseURL
        self.session = session
        self.interceptors = interceptors
    }

    @concurrent
    func fetch<E: Endpoint>(endpoint: E) async throws -> E.Response {
        var request = try endpoint.makeRequest(baseURL: baseURL, encoder: JSONEncoder())
        for interceptor in interceptors {
            request = try await interceptor.adapt(request)
        }

        let (data, response): (Data, URLResponse)

        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            throw APIError.taskCancellation
        } catch is CancellationError {
            throw APIError.taskCancellation
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        #if DEBUG
        Self.logger.debug("[\(httpResponse.statusCode)] \(request.httpMethod ?? "") \(request.url?.absoluteString ?? "")")
        #endif

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try endpoint.map(data, decoder: decoder)
            } catch {
                throw APIError.decodingError(error)
            }
        case 401:
            throw APIError.unauthorized
        case 404:
            throw APIError.notFound
        case 429:
            throw APIError.rateLimited
        case 500...599:
            let serverMessage = (try? decoder.decode(ServerError.self, from: data))?.message
            throw APIError.serverError(statusCode: httpResponse.statusCode, message: serverMessage)
        default:
            let serverMessage = (try? decoder.decode(ServerError.self, from: data))?.message
            throw APIError.requestFailed(statusCode: httpResponse.statusCode, message: serverMessage)
        }
    }
}
