import Foundation

struct Offer: Codable, Identifiable {
    let id: String
    let listingId: String
    let buyerId: String
    let sellerId: String
    let status: String      // "PENDING", "ACCEPTED", "REJECTED", "COMPLETED"
    let offeredPrice: Double?
    let createdAt: Date
    let updatedAt: Date
}

struct OfferListing: Codable {
    let title: String
}

struct OfferDetail: Codable, Identifiable {
    let id: String
    let listingId: String
    let buyerId: String
    let sellerId: String
    let status: String
    let offeredPrice: Double?
    let createdAt: Date
    let updatedAt: Date
    let listing: OfferListing
}

struct CreateOfferRequest: Codable {
    let listingId: String
    let offeredPrice: Double?
    let message: String
}

struct RespondOfferRequest: Codable {
    let action: String  // "ACCEPT" or "REJECT"
}
