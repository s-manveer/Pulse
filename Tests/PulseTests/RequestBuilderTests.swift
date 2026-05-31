import XCTest
@testable import Pulse

final class RequestBuilderTests: XCTestCase {
    var sut: RequestBuilder!
    
    override func setUp() {
        super.setUp()
        sut = RequestBuilder()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    func test_build_setsCorrectURL() throws {
            let request = try sut.build(from: MockEndpoint())
            XCTAssertEqual(request.url?.absoluteString, "https://api.test.com/users")
        }
        
        func test_build_setsCorrectHTTPMethod() throws {
            let request = try sut.build(from: MockEndpoint())
            XCTAssertEqual(request.httpMethod, "GET")
        }
        
        func test_build_withQueryParameters_appendsToURL() throws {
            struct SearchEndpoint: Endpoint {
                var baseURL: String { "https://api.test.com" }
                var path: String { "/search" }
                var method: HTTPMethod { .get }
                var queryParameters: [String: String]? { ["q": "swift", "limit": "10"] }
            }
            
            let request = try sut.build(from: SearchEndpoint())
            let components = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)
            let items = components?.queryItems ?? []
            
            XCTAssertTrue(items.contains(URLQueryItem(name: "q", value: "swift")))
            XCTAssertTrue(items.contains(URLQueryItem(name: "limit", value: "10")))
        }
        
        func test_build_withHeaders_setsCorrectly() throws {
            struct AuthEndpoint: Endpoint {
                var baseURL: String { "https://api.test.com" }
                var path: String { "/profile" }
                var method: HTTPMethod { .get }
                var headers: [String: String]? { ["X-Api-Key": "abc123"] }
            }
            
            let request = try sut.build(from: AuthEndpoint())
            XCTAssertEqual(request.value(forHTTPHeaderField: "X-Api-Key"), "abc123")
        }
        
        func test_build_withBody_setsJSONContentType() throws {
            struct LoginBody: Encodable {
                let email: String
                let password: String
            }
            
            struct LoginEndpoint: Endpoint {
                var baseURL: String { "https://api.test.com" }
                var path: String { "/login" }
                var method: HTTPMethod { .post }
                var body: Encodable? { LoginBody(email: "test@test.com", password: "123") }
            }
            
            let request = try sut.build(from: LoginEndpoint())
            XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
            XCTAssertNotNil(request.httpBody)
        }
        
        func test_build_withInvalidBaseURL_throwsInvalidURL() {
            struct BadEndpoint: Endpoint {
                var baseURL: String { "" }
                var path: String { "/test" }
                var method: HTTPMethod { .get }
            }
            
            XCTAssertThrowsError(try sut.build(from: BadEndpoint())) { error in
                XCTAssertEqual(error as? NetworkError, .invalidURL)
            }
        }
}
