import Foundation

// MARK: - Feed / Search item
struct ListingFeedImage: Codable {
    let id: String
    let imageUrl: String
    let thumbnailUrl: String?
}

struct ListingFeedItem: Codable, Identifiable {
    let id: String
    let userId: String
    let userName: String
    let userProfilePicture: String?
    let title: String
    let description: String?
    let price: Double?
    let status: String
    let condition: String
    let categories: [CategoryRef]
    let listingType: String
    let images: [ListingFeedImage]
    let location: String
    let isTradeable: Bool
    let viewsCount: Int
    let isFavorited: Bool
    let createdAt: Date
}

// MARK: - Detail item
struct ListingDetailImage: Codable {
    let id: String
    let imageUrl: String
    let displayOrder: Int
}

struct ListingDetail: Codable, Identifiable {
    let id: String
    let userId: String
    let userName: String
    let userProfilePicture: String?
    let userRating: Double
    let title: String
    let description: String?
    let price: Double?
    let condition: String
    let categories: [CategoryRef]
    let tradePreferences: [CategoryRef]
    let listingType: String
    let images: [ListingDetailImage]
    let location: String
    let isTradeable: Bool
    let status: String
    let viewsCount: Int
    let isFavorited: Bool
    let createdAt: Date
    let updatedAt: Date
}

// MARK: - Recently viewed
struct RecentlyViewedImage: Codable {
    let id: String
    let imageUrl: String
    let thumbnailUrl: String?
}

struct RecentlyViewedListing: Codable, Identifiable {
    let id: String
    let title: String
    let price: Double?
    let thumbnailUrl: String?
    let images: [RecentlyViewedImage]
    let viewedAt: Date
}

// MARK: - Home feed item
struct HomeForYouImage: Codable {
    let thumbnailUrl: String?
}

struct HomeForYouItem: Codable, Identifiable {
    let id: String
    let userId: String
    let userName: String
    let userProfilePicture: String?
    let title: String
    let description: String?
    let price: Double?
    let condition: String
    let listingType: String
    let categories: [CategoryRef]
    let images: [HomeForYouImage]
    let location: String
    let isTradeable: Bool
    let viewsCount: Int
    let isFavorited: Bool
    let createdAt: Date
}

// MARK: - Home response (includes categories, recentlyViewed, forYou)
struct HomeResponse: Codable {
    let categories: [AppCategory]?
    let recentlyViewed: [RecentlyViewedListing]?
    let forYou: [HomeForYouItem]
}

// MARK: - Listing preview (user listings)
struct ListingPreview: Codable, Identifiable {
    let id: String
    let title: String
    let price: Double?
    let condition: String
    let images: [String]
    let status: String
    let createdAt: Date
}

struct ListingPage: Codable {
    let content: [ListingPreview]
    let totalElements: Int
    let totalPages: Int
    let currentPage: Int
}

// MARK: - Create/Update requests
struct CreateListingRequest: Codable {
    let title: String
    let description: String
    let price: Double?
    let listingType: String
    let isTradeable: Bool?
    let categoryIds: [Int]
    let tradeCategoryIds: [Int]
    let condition: String
}

struct UpdateListingRequest: Codable {
    var title: String?
    var description: String?
    var price: Double?
    var listingType: String?
    var isTradeable: Bool?
    var status: String?
    var categoryIds: [Int]?
}

// MARK: - Paginated feed
struct FeedPage: Codable {
    let content: [ListingFeedItem]
    let totalElements: Int
    let totalPages: Int
    let currentPage: Int
}

// MARK: - Favorites
struct AddFavoriteRequest: Codable {
    let listingId: String
}
