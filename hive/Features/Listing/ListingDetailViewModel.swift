import Foundation
import Observation

@Observable
final class ListingDetailViewModel {
    var listing: ListingDetail?
    var isLoading = false
    var error: String?
    var isFavorited = false
    var showDeleteConfirm = false
    var offerPrice = ""

    private let api = APIClient.shared

    private struct FavoriteAddedResponse: Codable {
        let userId: String?
        let listingId: String?
        let createdAt: String?
    }

    func load(listingId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            listing = try await api.get(Endpoint.listing(listingId))
            isFavorited = listing?.isFavorited ?? false
        } catch {
            self.error = error.localizedDescription
        }
    }

    func toggleFavorite(listingId: String) async {
        do {
            if isFavorited {
                try await api.delete(Endpoint.removeFavorite(listingId))
                isFavorited = false
            } else {
                let _: FavoriteAddedResponse = try await api.post(
                    Endpoint.favorites,
                    body: AddFavoriteRequest(listingId: listingId)
                )
                isFavorited = true
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteListing(listingId: String) async -> Bool {
        do {
            try await api.delete(Endpoint.listing(listingId))
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }

    func sendBuyOffer(listingId: String, price: Double?) async -> Offer? {
        do {
            let req = CreateOfferRequest(
                listingId: listingId,
                offeredPrice: price,
                message: price != nil ? "I'd like to buy this." : "I'd like to trade for this."
            )
            return try await api.post(Endpoint.offers, body: req)
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }
}

struct EmptyResponse: Codable {}
