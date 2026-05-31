
import Foundation

public struct AuthInterceptor: Interceptor {
    private let token: String
    
    public init(token: String) {
        self.token = token
    }
    
    public func adapt(_ request: URLRequest) async throws -> URLRequest {
        var request = request
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        return request
    }
}
