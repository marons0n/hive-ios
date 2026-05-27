import SwiftUI

struct HomeView: View {
    @State private var vm = HomeViewModel()
    @Environment(AuthManager.self) private var authManager

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                // Header
                Section {
                    CategoryPillRow(
                        categories: vm.categories,
                        selectedIds: vm.selectedCategories,
                        onToggle: { vm.toggleCategory($0) },
                        onClear: { vm.clearCategories() }
                    )
                } header: {
                    HStack {
                        Text("🐝 hive")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                        Spacer()
                    }
                    .padding(.horizontal, HiveSpacing.md)
                    .padding(.vertical, HiveSpacing.sm)
                    .background(Color.hiveBackground)
                }

                // Recently Viewed
                if !vm.recentlyViewed.isEmpty {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: HiveSpacing.sm) {
                                ForEach(vm.recentlyViewed) { item in
                                    NavigationLink(value: AppRoute.listingDetail(id: item.id)) {
                                        RecentlyViewedCard(item: item)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, HiveSpacing.md)
                        }
                        .frame(height: 110)
                    } header: {
                        HStack {
                            Text("Recently Viewed")
                                .font(.hiveH3)
                            Spacer()
                        }
                        .padding(.horizontal, HiveSpacing.md)
                        .padding(.top, HiveSpacing.md)
                        .padding(.bottom, HiveSpacing.sm)
                        .background(Color.hiveBackground)
                    }
                }

                // For You
                Section {
                    if vm.isLoading && vm.forYouItems.isEmpty {
                        VStack { ProgressView() }.frame(maxWidth: .infinity).padding(.top, 40)
                    } else if vm.forYouItems.isEmpty && !vm.isLoading {
                        ContentUnavailableView(
                            "No Listings",
                            systemImage: "tag",
                            description: Text("Check back soon for new listings.")
                        )
                        .padding(.top, 40)
                    } else {
                        LazyVGrid(
                            columns: [GridItem(.flexible()), GridItem(.flexible())],
                            spacing: HiveSpacing.sm
                        ) {
                            ForEach(vm.forYouItems) { item in
                                NavigationLink(value: AppRoute.listingDetail(id: item.id)) {
                                    ListingCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, HiveSpacing.md)
                    }
                } header: {
                    HStack {
                        Text("For You")
                            .font(.hiveH3)
                        Spacer()
                    }
                    .padding(.horizontal, HiveSpacing.md)
                    .padding(.top, HiveSpacing.md)
                    .padding(.bottom, HiveSpacing.sm)
                    .background(Color.hiveBackground)
                }
            }
        }
        .background(Color.hiveBackground)
        .refreshable { await vm.refresh() }
        .task { await vm.loadFeed() }
    }
}

struct RecentlyViewedCard: View {
    let item: RecentlyViewedListing

    var body: some View {
        HStack(spacing: HiveSpacing.sm) {
            CachedAsyncImage(url: URL(string: item.thumbnailUrl ?? item.images.first?.imageUrl ?? ""))
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: HiveRadius.sm))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.hiveSmall)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                if let price = item.price {
                    Text(price, format: .currency(code: "USD"))
                        .font(.hiveCaption)
                        .foregroundStyle(Color.hiveAccent)
                }
            }
        }
        .frame(width: 200)
        .padding(HiveSpacing.sm)
        .background(Color.hiveSurface)
        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
        .shadow(color: .black.opacity(0.04), radius: 4)
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .environment(AuthManager())
}
