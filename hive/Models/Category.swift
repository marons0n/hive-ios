import Foundation

struct AppCategory: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String?
    let listingCount: Int
}

struct CategoryRef: Codable, Identifiable {
    let id: Int
    let name: String
}
