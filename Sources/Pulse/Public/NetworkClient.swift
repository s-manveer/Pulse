
import Foundation

public protocol NetworkClient: Sendable {
    func request<T: Decodable>(_ endpoint: any Endpoint) async throws -> T
}
