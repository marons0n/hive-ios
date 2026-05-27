import SwiftUI

struct FavoritesView: View {
    @State private var favorites: [FavoriteItem] = []
    @State private var isLoading = false
    @State private var error: String?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if favorites.isEmpty {
                ContentUnavailableView(
                    "No Favorites",
                    systemImage: "heart",
                    description: Text("Items you favorite will appear here.")
                )
            } else {
                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: HiveSpacing.sm
                    ) {
                        ForEach(favorites) { item in
                            NavigationLink(value: AppRoute.listingDetail(id: item.listing.id)) {
                                FavoriteCard(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(HiveSpacing.md)
                }
                .refreshable { await load() }
            }
        }
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.large)
        .background(Color.hiveBackground)
        .task { await load() }
        .hiveToast($error)
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            // Backend returns {content: [...]} or flat array — handle both
            if let page: FavoritesPage = try? await APIClient.shared.get(Endpoint.favorites) {
                favorites = page.content
            } else {
                favorites = try await APIClient.shared.get(Endpoint.favorites)
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}

struct FavoritesPage: Codable {
    let content: [FavoriteItem]
}

struct FavoriteCard: View {
    let item: FavoriteItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CachedAsyncImage(url: URL(string: item.listing.thumbnailUrl ?? ""))
                .frame(height: 140)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.listing.title)
                    .font(.hiveSmall)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                if let price = item.listing.price {
                    Text(price, format: .currency(code: "USD"))
                        .font(.hiveSmall)
                        .foregroundStyle(Color.hiveAccent)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }
}

#Preview {
    NavigationStack {
        FavoritesView()
    }
    .environment(AuthManager())
}
