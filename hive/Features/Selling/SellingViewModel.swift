import Foundation
import Observation

@Observable
final class SellingViewModel {
    var listings: [ListingPreview] = []
    var isLoading = false
    var error: String?
    var selectedStatus = "ACTIVE"

    private let api = APIClient.shared

    func load(userId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let page: ListingPage = try await api.get(
                Endpoint.userListings(userId),
                queryItems: [URLQueryItem(name: "status", value: selectedStatus)]
            )
            listings = page.content
        } catch {
            self.error = error.localizedDescription
        }
    }
}
