
import Foundation
@testable import Pulse

extension URLSessionNetworkClient {
    static func makeMockClient(
        interceptors: [Interceptor] = [],
        retryPolicy: RetryPolicy = .none
    ) -> URLSessionNetworkClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        
        return URLSessionNetworkClient(
            session: session,
            interceptors: interceptors,
            retryPolicy: retryPolicy
        )
    }
}

struct MockEndpoint: Endpoint {
    var baseURL: String = "https://api.example.com"
    var path: String = "/users"
    var method: HTTPMethod = .get
}

struct MockUser: Decodable, Equatable {
    let id: Int
    let name: String
}
