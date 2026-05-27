import SwiftUI

struct ListingDetailView: View {
    let listingId: String
    @State private var vm = ListingDetailViewModel()
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    // Local UI state — avoids the @Observable/@State binding limitation
    @State private var showDeleteConfirm = false
    @State private var showBuyPanel = false
    @State private var errorMessage: String?

    private var isOwner: Bool {
        vm.listing?.userId == authManager.currentUser?.id
    }

    var body: some View {
        ZStack(alignment: .top) {
            if vm.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let listing = vm.listing {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // Image carousel
                        ImageCarouselView(imageUrls: listing.images.map { $0.imageUrl })
                            .frame(height: 340)
                            .ignoresSafeArea(edges: .top)

                        VStack(alignment: .leading, spacing: HiveSpacing.md) {
                            // Title & Price
                            VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                                Text(listing.title)
                                    .font(.hiveH2)

                                HStack {
                                    if let price = listing.price {
                                        Text(price, format: .currency(code: "USD"))
                                            .font(.hiveH3)
                                            .foregroundStyle(Color.hiveAccent)
                                    }
                                    if listing.isTradeable {
                                        Text("· Open to Trade")
                                            .font(.hiveSmall)
                                            .foregroundStyle(Color.hiveTextMuted)
                                    }
                                }
                            }

                            Divider()

                            // Description
                            if let desc = listing.description, !desc.isEmpty {
                                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                                    Text("Description")
                                        .font(.hiveBodySemibold)
                                    Text(desc)
                                        .font(.hiveBody)
                                        .foregroundStyle(Color.hiveTextMuted)
                                }
                            }

                            // Details
                            VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                                Text("Details")
                                    .font(.hiveBodySemibold)
                                DetailRow(label: "Condition", value: listing.condition.capitalized)
                                DetailRow(label: "Location", value: listing.location)
                                if !listing.categories.isEmpty {
                                    DetailRow(label: "Categories", value: listing.categories.map { $0.name }.joined(separator: ", "))
                                }
                            }

                            Divider()

                            // Seller
                            NavigationLink(value: AppRoute.profile(userId: listing.userId)) {
                                SellerRow(listing: listing)
                            }
                            .buttonStyle(.plain)

                            Divider()

                            // Actions
                            if !isOwner {
                                VStack(spacing: HiveSpacing.sm) {
                                    if listing.price != nil {
                                        Button("Make an Offer") { showBuyPanel = true }
                                            .buttonStyle(HivePrimaryButtonStyle())
                                    }
                                    Button("Message Seller") { }
                                        .buttonStyle(HiveSecondaryButtonStyle())
                                }
                            } else {
                                HStack(spacing: HiveSpacing.sm) {
                                    NavigationLink(value: AppRoute.editListing(id: listingId)) {
                                        Text("Edit Listing")
                                            .font(.hiveBodySemibold)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14)
                                            .background(Color.hiveSurface)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: HiveRadius.pill)
                                                    .stroke(Color.hiveBorder, lineWidth: 1.5)
                                            )
                                            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
                                    }
                                    .buttonStyle(.plain)

                                    Button("Delete") { showDeleteConfirm = true }
                                        .font(.hiveBodySemibold)
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(Color.hiveError)
                                        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
                                }
                            }
                        }
                        .padding(HiveSpacing.md)
                    }
                }
                .ignoresSafeArea(edges: .top)
            }

            // Floating header
            HStack {
                CircleIconButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                CircleIconButton(
                    systemName: vm.isFavorited ? "heart.fill" : "heart",
                    action: { Task { await vm.toggleFavorite(listingId: listingId) } },
                    foreground: vm.isFavorited ? .red : .black
                )
            }
            .padding(.horizontal, HiveSpacing.md)
            .padding(.top, 56)
        }
        .navigationBarHidden(true)
        .background(Color.hiveBackground)
        .task { await vm.load(listingId: listingId) }
        .onChange(of: vm.error) { _, newError in
            errorMessage = newError
        }
        .alert("Delete Listing?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                Task {
                    if await vm.deleteListing(listingId: listingId) {
                        dismiss()
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        .hiveToast($errorMessage, type: .error)
    }
}

private struct DetailRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.hiveSmall)
                .foregroundStyle(Color.hiveTextMuted)
                .frame(width: 90, alignment: .leading)
            Text(value)
                .font(.hiveSmall)
        }
    }
}

private struct SellerRow: View {
    let listing: ListingDetail
    var body: some View {
        HStack(spacing: HiveSpacing.sm) {
            AvatarImage(url: listing.userProfilePicture, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(listing.userName)
                    .font(.hiveBodySemibold)
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.hiveAccent)
                    Text(String(format: "%.1f", listing.userRating))
                        .font(.hiveCaption)
                        .foregroundStyle(Color.hiveTextMuted)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundStyle(Color.hiveTextMuted)
        }
    }
}
