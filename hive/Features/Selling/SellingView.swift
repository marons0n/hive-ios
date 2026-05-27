import SwiftUI

struct SellingView: View {
    @State private var vm = SellingViewModel()
    @Environment(AuthManager.self) private var authManager
    @State private var showCreateListing = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                // Status filter
                Picker("Status", selection: $vm.selectedStatus) {
                    Text("Active").tag("ACTIVE")
                    Text("Sold").tag("SOLD")
                    Text("Inactive").tag("INACTIVE")
                }
                .pickerStyle(.segmented)
                .padding(HiveSpacing.md)
                .background(Color.hiveBackground)

                if vm.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if vm.listings.isEmpty {
                    ContentUnavailableView(
                        "No Listings",
                        systemImage: "tag",
                        description: Text("Tap + to create your first listing.")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: [GridItem(.flexible()), GridItem(.flexible())],
                            spacing: HiveSpacing.sm
                        ) {
                            ForEach(vm.listings) { listing in
                                NavigationLink(value: AppRoute.listingDetail(id: listing.id)) {
                                    SellingCard(listing: listing)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(HiveSpacing.md)
                        .padding(.bottom, 80)
                    }
                    .refreshable { await reloadIfNeeded() }
                }
            }
            .background(Color.hiveBackground)

            // FAB
            Button {
                showCreateListing = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 56, height: 56)
                    .background(Color.hiveAccent)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
            }
            .padding(.trailing, HiveSpacing.lg)
            .padding(.bottom, 90) // above tab bar
        }
        .navigationTitle("My Listings")
        .navigationBarTitleDisplayMode(.large)
        .task { await reloadIfNeeded() }
        .onChange(of: vm.selectedStatus) { Task { await reloadIfNeeded() } }
        .sheet(isPresented: $showCreateListing) {
            NavigationStack {
                CreateListingView()
            }
            .onDisappear { Task { await reloadIfNeeded() } }
        }
        .hiveToast($vm.error)
    }

    private func reloadIfNeeded() async {
        guard let userId = authManager.currentUser?.id else { return }
        await vm.load(userId: userId)
    }
}

struct SellingCard: View {
    let listing: ListingPreview

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CachedAsyncImage(url: URL(string: listing.images.first ?? ""))
                .frame(height: 140)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.title)
                    .font(.hiveSmall)
                    .fontWeight(.semibold)
                    .lineLimit(2)

                HStack {
                    if let price = listing.price {
                        Text(price, format: .currency(code: "USD"))
                            .font(.hiveSmall)
                            .foregroundStyle(Color.hiveAccent)
                    } else {
                        Text("Trade")
                            .font(.hiveCaption)
                            .foregroundStyle(Color.hiveTextMuted)
                    }
                    Spacer()
                    StatusBadge(status: listing.status)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }
}

struct StatusBadge: View {
    let status: String
    var body: some View {
        Text(status.capitalized)
            .font(.hiveCaptionSemibold)
            .foregroundStyle(statusColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(statusColor.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.sm))
    }

    private var statusColor: Color {
        switch status.uppercased() {
        case "ACTIVE": return .green
        case "SOLD":   return Color.hiveTextMuted
        default:       return .orange
        }
    }
}

#Preview {
    NavigationStack {
        SellingView()
    }
    .environment(AuthManager())
}
