
import Foundation

public final class URLSessionNetworkClient: NetworkClient {
    private let session: URLSession
    private let requestBuilder: RequestBuilder
    private let interceptors: [Interceptor]
    private let retryPolicy: RetryPolicy
    
    public init(session: URLSession = .shared, interceptors: [Interceptor] = [], retryPolicy: RetryPolicy = .default) {
        self.session = session
        self.requestBuilder = RequestBuilder()
        self.interceptors = interceptors
        self.retryPolicy = retryPolicy
    }
    
    public func request<T: Decodable>(_ endpoint: any Endpoint) async throws -> T {
        var urlRequest = try requestBuilder.build(from: endpoint)
        
        for interceptor in interceptors {
            urlRequest = try await interceptor.adapt(urlRequest)
        }
        
        return try await performWithRetry(request: urlRequest, attempt: 0)
    }
    
    private func performWithRetry<T: Decodable>(
        request: URLRequest,
        attempt: Int
    ) async throws -> T {
        do {
            return try await perform(request: request)
        } catch NetworkError.serverError(statusCode: let statusCode)
                    where retryPolicy.shouldRetry(statusCode: statusCode, currentAttempt: attempt)
        {
            try await Task.sleep(for: retryPolicy.delay(for: attempt))
            return try await performWithRetry(request: request, attempt: attempt + 1)
        }
        
    }
    
    private func perform<T: Decodable>(request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        
        try validateStatusCode(httpResponse.statusCode)
        
        guard !data.isEmpty else { throw NetworkError.noData }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        }
        catch {
            throw NetworkError.decodingFailed(error)
        }
    }
    
    private func validateStatusCode(_ statusCode: Int) throws {
        switch statusCode {
        case 200...299:
            break
        case 401:
            throw NetworkError.unauthorized
        default:
            throw NetworkError.serverError(statusCode: statusCode)
        }
    }
}
