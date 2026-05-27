import Foundation

struct FavoriteListing: Codable, Identifiable {
    let id: String
    let title: String
    let price: Double?
    let thumbnailUrl: String?
    let status: String
}

struct FavoriteItem: Codable, Identifiable {
    let id: String
    let listing: FavoriteListing
    let createdAt: Date
}
