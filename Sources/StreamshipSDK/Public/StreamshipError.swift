import Foundation

public enum StreamshipError: Error, Sendable, Equatable {
    case invalidConfig(String)
    case tokenUnavailable
    case unauthorized
    case rateLimited(retryAfter: TimeInterval?)
    case networkError(String)
    case decodingError(String)
    case serverError(status: Int, body: String)
}
