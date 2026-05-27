import Foundation
import Observation

@Observable
final class SearchViewModel {
    var results: [ListingFeedItem] = []
    var isLoading = false
    var error: String?
    private var searchTask: Task<Void, Never>?

    func search(query: String) async {
        guard !query.trimmed.isEmpty else { results = []; return }
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            isLoading = true
            do {
                let page: FeedPage = try await APIClient.shared.get(
                    Endpoint.listings,
                    queryItems: [URLQueryItem(name: "q", value: query)]
                )
                results = page.content
            } catch {
                if !Task.isCancelled {
                    self.error = error.localizedDescription
                }
            }
            isLoading = false
        }
    }
}
