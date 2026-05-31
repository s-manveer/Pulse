
import Foundation

public struct RetryPolicy: Sendable {
    public let maxRetries: Int
    public let retryableStatusCodes: Set<Int>
    
    public init(
        maxRetries: Int = 3,
        retryableStatusCodes: Set<Int> = [408, 429, 500, 502, 503, 504]
    ) {
        self.maxRetries = maxRetries
        self.retryableStatusCodes = retryableStatusCodes
    }
    
    public static let `default` = RetryPolicy()
    public static let none: RetryPolicy = .init(maxRetries: 0)
    
    func shouldRetry(statusCode: Int, currentAttempt: Int) -> Bool {
        currentAttempt < maxRetries &&
        retryableStatusCodes.contains(statusCode)
    }
    
    func delay(for attempt: Int) -> Duration {
        let seconds = pow(2.0, Double(attempt))
        return .seconds(seconds)
    }
}
