import Foundation

enum AppRoute: Hashable {
    case listingDetail(id: String)
    case editListing(id: String)
    case profile(userId: String)
    case messageThread(conversationId: String)
    case userListings(userId: String)
}
