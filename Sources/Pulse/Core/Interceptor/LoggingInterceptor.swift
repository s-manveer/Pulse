
import Foundation

public struct LoggingInterceptor: Interceptor {
    
    public init() { }
    
    public func adapt(_ request: URLRequest) async throws -> URLRequest {
        print("[Pulse] \(request.httpMethod ?? "httpMethod-missing") \(request.url?.absoluteString ?? "url-missing")")
        
        return request
    }
}
