
import Foundation
@testable import Pulse

final class MockNetworkClient: NetworkClient, @unchecked Sendable {
    var result: (any Decodable)?
    var errorToThrow: NetworkError?
    var requestedEndpoints: [any Endpoint] = []
    
    func request<T>(_ endpoint: any Endpoint) async throws -> T where T : Decodable {
        requestedEndpoints.append(endpoint)
        
        if let error = errorToThrow {
            throw error
        }
        
        guard let result = result as? T else {
            throw NetworkError.decodingFailed(
                DecodingError.typeMismatch(T.self, .init(codingPath: [], debugDescription: "Mock type mismatch"))
            )
        }
        
        return result
    }
}
