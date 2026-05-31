
# Pulse

A lightweight, generic Swift networking library built as a Swift Package.
Clean async/await API, protocol-driven design, zero third-party dependencies.

## Features
- Generic `async/await` request method
- Type-safe endpoint definitions via protocol
- Interceptor pipeline (auth, logging)
- Automatic retry with exponential backoff
- Full unit test coverage without real network calls
- Swift 6 strict concurrency compliant

## Requirements
- iOS 16+ / macOS 13+
- Swift 6.2+
- Xcode 16+

## Installation

### Swift Package Manager
```swift
dependencies: [
    .package(url: "https://github.com/YOUR_USERNAME/Pulse.git", from: "1.0.0")
]
```

## Usage

### Define an endpoint
```swift
enum UserEndpoint: Endpoint {
    case profile(id: Int)
    case repos(id: Int)

    var baseURL: String { "https://api.github.com" }

    var path: String {
        switch self {
        case .profile(let id): return "/users/\(id)"
        case .repos(let id):   return "/users/\(id)/repos"
        }
    }

    var method: HTTPMethod { .get }
}
```

### Make a request
```swift
let client = URLSessionNetworkClient(
    interceptors: [LoggingInterceptor(), AuthInterceptor(token: token)],
    retryPolicy: .default
)

let user: User = try await client.request(UserEndpoint.profile(id: 1))
```

## Architecture
- `Public/` — Protocols and types consumers interact with
- `Core/` — URLSession-backed implementation, interceptors, retry logic
- `Support/` — Shared utilities
