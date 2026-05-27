import Foundation

enum Endpoint {
    // Auth (Supabase direct)
    static let supabaseSignIn   = "/auth/v1/token?grant_type=password"
    static let supabaseSignUp   = "/auth/v1/signup"
    static let supabaseVerify   = "/auth/v1/verify"
    static let supabaseRecover  = "/auth/v1/recover"
    static let supabaseUser     = "/auth/v1/user"

    // Users
    static let me               = "/users/me"
    static let userSearch       = "/users/search"
    static func user(_ id: String)          -> String { "/users/\(id)" }
    static func userListings(_ id: String)  -> String { "/users/\(id)/listings" }
    static func userFavorites(_ id: String) -> String { "/users/\(id)/favorites" }
    static func removeUserFavorite(_ userId: String, _ listingId: String) -> String {
        "/users/\(userId)/favorites/\(listingId)"
    }

    // Categories
    static let categories       = "/categories"

    // Listings
    static let listings         = "/listings"
    static let recentlyViewed   = "/listings/recently-viewed"
    static func listing(_ id: String)       -> String { "/listings/\(id)" }
    static func listingImages(_ id: String) -> String { "/listings/\(id)/images" }
    static func listingStatus(_ id: String) -> String { "/listings/\(id)/status" }

    // Favorites
    static let favorites        = "/favorites"
    static func removeFavorite(_ listingId: String) -> String { "/favorites/\(listingId)" }

    // Home
    static let home             = "/home"

    // Conversations
    static let conversations    = "/conversations"
    static func conversationMessages(_ id: String) -> String { "/conversations/\(id)/messages" }
    static func markRead(_ id: String)             -> String { "/conversations/\(id)/mark-read" }

    // Messages
    static let unreadCount      = "/messages/unread-count"

    // Offers
    static let offers           = "/offers"
    static func offer(_ id: String)          -> String { "/offers/\(id)" }
    static func completeOffer(_ id: String)  -> String { "/offers/\(id)/complete" }
}
