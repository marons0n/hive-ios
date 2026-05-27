import Foundation

enum APIError: LocalizedError {
    case unauthorized
    case invalidResponse
    case httpError(statusCode: Int, message: String?)
    case decodingError(Error)
    case networkError(Error)
    case unknown

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "You are not signed in. Please sign in and try again."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let code, let msg):
            if let msg { return msg }
            return "Server error (code \(code))."
        case .decodingError:
            return "Could not parse the server response."
        case .networkError(let err):
            return err.localizedDescription
        case .unknown:
            return "An unknown error occurred."
        }
    }
}
