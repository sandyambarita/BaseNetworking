//
//  APIError.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation

enum APIError: Error, LocalizedError, Sendable {
    case invalidURL
    case invalidResponse
    case unauthorized
    case notFound
    case rateLimited
    case serverError(statusCode: Int, message: String?)
    case requestFailed(statusCode: Int, message: String?)
    case decodingError(Error)
    case networkError(Error)
    case taskCancellation

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request URL."
        case .invalidResponse:
            return "Invalid response from server. Please try again."
        case .unauthorized:
            return "Your session has expired. Please log in again."
        case .notFound:
            return "The requested resource was not found."
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again."
        case .serverError(_, let message):
            return message ?? "Server error occurred. Please try again later."
        case .requestFailed(_, let message):
            return message ?? "Request failed. Please try again."
        case .decodingError:
            return "Failed to process data from server."
        case .networkError(let error):
            return error.localizedDescription
        case .taskCancellation:
            return "Task was cancelled."
        }
    }
}

struct ServerError: Decodable, Sendable {
    let message: String
}
