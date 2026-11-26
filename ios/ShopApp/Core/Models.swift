import Foundation

struct Rating: Codable, Hashable { let rate: Double; let count: Int }

struct Product: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let imageUrl: URL?
    let rating: Rating

    enum CodingKeys: String, CodingKey {
        case id, title, price, description, category, rating
        case imageUrl = "image"
    }
}

struct Category: Codable, Identifiable, Hashable { let id: String; let name: String }

struct CategoryProducts: Codable { let topRated: [Product]; let more: [Product] }

struct Enquiry: Encodable {
    let productId: Int
    let name: String
    let email: String
    let phone: String?
    let message: String
}
