//
//  APIClient.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//


func fetch<T: Decodable>(request: URLRequest, type: T.Type) async throws -> T {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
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
        guard (200...299).contains(httpResponse.statusCode) else {
            let serverError = try JSONDecoder().decode(ServerError.self, from: data)
            throw APIError.requestFailed(statusCode: httpResponse.statusCode, message: serverError.message)
            //404-doesnt exist
            //401-auth problems
            //429-rate limit
            //500-599-server error
        }
        
        return try JSONDecoder().decode( T.self, from: data)
    }