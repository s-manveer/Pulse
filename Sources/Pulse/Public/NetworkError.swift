
public enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingFailed(Error)
    case serverError(statusCode: Int)
    case unauthorized
    case requestFailed(Error)
    case unknown
}

extension NetworkError: Equatable {
    public static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL): return true
        case (.noData, .noData): return true
        case (.unauthorized, .unauthorized): return true
        case (.unknown, .unknown): return true
        case (.serverError(let a), .serverError(let b)): return a == b
        case (.requestFailed, .requestFailed): return true
        case (.decodingFailed, .decodingFailed): return true
        default: return false
        }
    }
}
