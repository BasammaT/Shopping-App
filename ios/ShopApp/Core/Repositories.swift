import Foundation

/// What the UI needs from "the catalogue". Views never know about HTTP.
protocol CatalogRepository {
    func featured() async throws -> [Product]
    func categories() async throws -> [Category]
    func products(in category: Category) async throws -> CategoryProducts
    func search(_ term: String) async throws -> [Product]
}

protocol EnquiryRepository {
    func submit(_ enquiry: Enquiry) async throws
}

struct RemoteRepository: CatalogRepository, EnquiryRepository {
    let api: APIClient

    func featured() async throws -> [Product] {
        let products: [Product] = try await api.get("products")
        return Array(products.sorted(by: Self.byRating).prefix(5))
    }

    func categories() async throws -> [Category] {
        let ids: [String] = try await api.get("products/categories")
        return ids.map { Category(id: $0, name: Self.titleCase($0)) }
    }

    func products(in category: Category) async throws -> CategoryProducts {
        let products: [Product] = try await api.get("products/category/\(category.id)")
        let sorted = products.sorted(by: Self.byRating)
        return CategoryProducts(topRated: Array(sorted.prefix(2)), more: Array(sorted.dropFirst(2)))
    }

    func search(_ term: String) async throws -> [Product] {
        let query = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        let products: [Product] = try await api.get("products")
        return products.filter {
            $0.title.localizedCaseInsensitiveContains(query)
                || $0.description.localizedCaseInsensitiveContains(query)
                || $0.category.localizedCaseInsensitiveContains(query)
        }
    }

    func submit(_ enquiry: Enquiry) async throws {
        // Fake Store API has no enquiry endpoint; simulate submission locally.
        try await Task.sleep(nanoseconds: 300_000_000)
    }

    private static func byRating(_ lhs: Product, _ rhs: Product) -> Bool {
        if lhs.rating.rate != rhs.rating.rate { return lhs.rating.rate > rhs.rating.rate }
        return lhs.rating.count > rhs.rating.count
    }

    private static func titleCase(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }
}
