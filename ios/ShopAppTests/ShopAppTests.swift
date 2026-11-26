import XCTest
@testable import ShopApp

final class EnquiryFormTests: XCTestCase {
    func testValidFormPasses() {
        let f = EnquiryForm(name: "Ann", email: "ann@example.com", phone: "", message: "Hi")
        XCTAssertTrue(f.isValid)
        XCTAssertNil(f.payload(productId: 1).phone)   // blank phone omitted
    }
    func testInvalidEmailBlocksSubmit() {
        XCTAssertFalse(EnquiryForm(name: "Ann", email: "ann@", phone: "", message: "Hi").isValid)
    }
    func testMissingMessageBlocksSubmit() {
        XCTAssertFalse(EnquiryForm(name: "Ann", email: "a@b.co", phone: "", message: "  ").isValid)
    }
}

private struct StubEnquiries: EnquiryRepository {
    var error: Error?
    func submit(_ enquiry: Enquiry) async throws { if let error { throw error } }
}
private let sample = Product(id: 1, title: "Ring", price: 9, description: "d", category: "jewelery",
                             imageUrl: nil, rating: Rating(rate: 4, count: 2))
private let validForm = EnquiryForm(name: "Ann", email: "ann@example.com", phone: "", message: "Hi")

@MainActor final class EnquiryViewModelTests: XCTestCase {
    func testSuccessMovesToSent() async {
        let vm = EnquiryViewModel(product: sample, repo: StubEnquiries())
        vm.form = validForm
        await vm.submit()
        XCTAssertEqual(vm.status, .sent)
    }
    func testFailureIsSurfaced() async {
        let vm = EnquiryViewModel(product: sample, repo: StubEnquiries(error: APIError.network))
        vm.form = validForm
        await vm.submit()
        if case .failed = vm.status {} else { XCTFail("expected failure") }
    }
    func testInvalidFormDoesNotSubmit() async {
        let vm = EnquiryViewModel(product: sample, repo: StubEnquiries())
        await vm.submit()
        XCTAssertEqual(vm.status, .editing)
    }
}

final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) -> (Int, Data))?
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let (code, data) = Self.handler!(request)
        let response = HTTPURLResponse(url: request.url!, statusCode: code, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

final class APIClientTests: XCTestCase {
    private func client() -> APIClient {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [StubURLProtocol.self]
        return APIClient(baseURL: URL(string: "http://test")!, session: URLSession(configuration: cfg))
    }

    func testDecodesProducts() async throws {
        StubURLProtocol.handler = { _ in (200, Data(#"[{"id":1,"title":"Ring","price":9.5,"description":"d","category":"jewelery","image":"http://i/1.png","rating":{"rate":4.1,"count":3}}]"#.utf8)) }
        let products: [Product] = try await client().get("products")
        XCTAssertEqual(products.first?.title, "Ring")
        XCTAssertEqual(products.first?.imageUrl?.absoluteString, "http://i/1.png")
    }

    func testServerErrorMessageIsSurfaced() async {
        StubURLProtocol.handler = { _ in (400, Data(#"{"error":{"message":"email: Invalid email"}}"#.utf8)) }
        do {
            try await client().post("api/enquiries", body: validForm.payload(productId: 1))
            XCTFail("expected error")
        } catch {
            XCTAssertEqual(error.localizedDescription, "email: Invalid email")
        }
    }
}

final class FakeStoreRepositoryTests: XCTestCase {
    private func makeRepo(handler: @escaping (URLRequest) -> (Int, Data)) -> RemoteRepository {
        StubURLProtocol.handler = handler
        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [StubURLProtocol.self]
        let api = APIClient(baseURL: URL(string: "https://fakestoreapi.com")!, session: URLSession(configuration: cfg))
        return RemoteRepository(api: api)
    }

    private let productsJSON = Data("""
    [
      {"id":1,"title":"Ring","price":10.0,"description":"Gold","category":"jewelery","image":"https://fakestoreapi.com/img/1.jpg","rating":{"rate":4.2,"count":10}},
      {"id":2,"title":"Drive","price":20.0,"description":"SSD","category":"electronics","image":"https://fakestoreapi.com/img/2.jpg","rating":{"rate":4.9,"count":50}},
      {"id":3,"title":"Jacket","price":30.0,"description":"Cotton","category":"men's clothing","image":"https://fakestoreapi.com/img/3.jpg","rating":{"rate":4.5,"count":20}}
    ]
    """.utf8)

    func testFeaturedSortsByRating() async throws {
        var requestedPath: String?
        let repo = makeRepo { req in
            requestedPath = req.url?.path
            return (200, self.productsJSON)
        }
        let featured = try await repo.featured()
        XCTAssertEqual(requestedPath, "/products")
        XCTAssertEqual(featured.map(\.id), [2, 3, 1])
    }

    func testCategoriesAndCategoryProducts() async throws {
        let repo = makeRepo { req in
            if req.url?.path == "/products/categories" {
                return (200, Data(#"["jewelery","men's clothing"]"#.utf8))
            }
            XCTAssertEqual(req.url?.path, "/products/category/men's clothing")
            return (200, self.productsJSON)
        }
        let cats = try await repo.categories()
        XCTAssertEqual(cats.map(\.name), ["Jewelery", "Men's clothing"])

        let catProducts = try await repo.products(in: cats[1])
        XCTAssertEqual(catProducts.topRated.map(\.id), [2, 3])
        XCTAssertEqual(catProducts.more.map(\.id), [1])
    }

    func testSearchFiltersLocally() async throws {
        let repo = makeRepo { _ in (200, self.productsJSON) }
        let results = try await repo.search("ssd")
        XCTAssertEqual(results.map(\.id), [2])
    }
}
