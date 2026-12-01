enum APIError: Error {
    case invalidResponse
    case requestFailed(statusCode: Int, message: String)
    case networkError(Error)
    case taskCancellation
}

struct ServerError: Decodable {
    let message: String
}

import Playgrounds