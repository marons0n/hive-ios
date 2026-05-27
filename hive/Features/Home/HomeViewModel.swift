import Foundation
import Observation

@Observable
final class HomeViewModel {
    var categories: [AppCategory] = []
    var selectedCategories: Set<Int> = []
    var recentlyViewed: [RecentlyViewedListing] = []
    var forYouItems: [HomeForYouItem] = []
    var isLoading = false
    var error: String?

    private let api = APIClient.shared

    func loadFeed() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadCategories() }
            group.addTask { await self.loadHome() }
        }
    }

    func refresh() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadCategories() }
            group.addTask { await self.loadHome() }
        }
    }

    func toggleCategory(_ id: Int) {
        if selectedCategories.contains(id) {
            selectedCategories.remove(id)
        } else {
            selectedCategories.insert(id)
        }
        Task { await loadHome() }
    }

    func clearCategories() {
        selectedCategories.removeAll()
        Task { await loadHome() }
    }

    private func loadCategories() async {
        do {
            categories = try await api.get(Endpoint.categories)
        } catch {
            print("Categories error: \(error)")
        }
    }

    private func loadHome() async {
        do {
            var queryItems: [URLQueryItem] = []
            for id in selectedCategories {
                queryItems.append(URLQueryItem(name: "category", value: "\(id)"))
            }
            let response: HomeResponse = try await api.get(
                Endpoint.home,
                queryItems: queryItems.isEmpty ? nil : queryItems
            )
            recentlyViewed = response.recentlyViewed ?? []
            forYouItems = response.forYou
        } catch {
            print("Home error: \(error)")
            self.error = error.localizedDescription
        }
    }
}
