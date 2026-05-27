import SwiftUI

struct SearchView: View {
    @State private var vm = SearchViewModel()
    @State private var query = ""

    var body: some View {
        Group {
            if vm.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !query.isEmpty && vm.results.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                List(vm.results) { listing in
                    NavigationLink(value: AppRoute.listingDetail(id: listing.id)) {
                        SearchResultRow(listing: listing)
                    }
                    .listRowBackground(Color.hiveSurface)
                }
                .listStyle(.plain)
                .background(Color.hiveBackground)
            }
        }
        .navigationTitle("Search")
        .searchable(text: $query, prompt: "Search listings...")
        .onChange(of: query) { _, newValue in
            Task { await vm.search(query: newValue) }
        }
    }
}

struct SearchResultRow: View {
    let listing: ListingFeedItem

    var body: some View {
        HStack(spacing: HiveSpacing.md) {
            CachedAsyncImage(url: URL(string: listing.images.first?.thumbnailUrl ?? listing.images.first?.imageUrl ?? ""))
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: HiveRadius.sm))

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.title)
                    .font(.hiveBodySemibold)
                    .lineLimit(1)
                if let price = listing.price {
                    Text(price, format: .currency(code: "USD"))
                        .font(.hiveSmall)
                        .foregroundStyle(Color.hiveAccent)
                } else {
                    Text("Trade only")
                        .font(.hiveSmall)
                        .foregroundStyle(Color.hiveTextMuted)
                }
                Text(listing.location)
                    .font(.hiveCaption)
                    .foregroundStyle(Color.hiveTextMuted)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
    .environment(AuthManager())
}
