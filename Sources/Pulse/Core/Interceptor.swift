
import Foundation

public protocol Interceptor: Sendable {
    func adapt(_ request: URLRequest) async throws -> URLRequest
}
