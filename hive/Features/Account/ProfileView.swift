import SwiftUI
import PhotosUI

struct ProfileView: View {
    let userId: String
    @State private var vm = ProfileViewModel()
    @Environment(AuthManager.self) private var authManager

    private var isOwnProfile: Bool { userId == authManager.currentUser?.id }

    var body: some View {
        ScrollView {
            VStack(spacing: HiveSpacing.lg) {
                // Header
                VStack(spacing: HiveSpacing.md) {
                    ZStack(alignment: .bottomTrailing) {
                        AvatarImage(url: vm.user?.profilePicture, size: 90)

                        if isOwnProfile && vm.isEditing {
                            PhotosPicker(selection: $vm.avatarPickerItem, matching: .images) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.white)
                                    .frame(width: 28, height: 28)
                                    .background(Color.hiveAccent)
                                    .clipShape(Circle())
                            }
                        }
                    }

                    VStack(spacing: 4) {
                        Text(vm.user?.fullName ?? "")
                            .font(.hiveH2)
                        if let uni = vm.user?.university {
                            Text(uni)
                                .font(.hiveSmall)
                                .foregroundStyle(Color.hiveTextMuted)
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.hiveAccent)
                            Text(String(format: "%.1f", vm.user?.rating ?? 0.0))
                                .font(.hiveSmall)
                            Text("(\(vm.user?.totalReviews ?? 0) reviews)")
                                .font(.hiveCaption)
                                .foregroundStyle(Color.hiveTextMuted)
                        }
                    }
                }
                .padding(.top, HiveSpacing.md)

                // Bio
                if vm.isEditing {
                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("Bio").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                        TextEditor(text: $vm.draftBio)
                            .font(.hiveBody)
                            .frame(minHeight: 80)
                            .padding(HiveSpacing.sm)
                            .background(Color.hiveSurface)
                            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
                            .overlay(RoundedRectangle(cornerRadius: HiveRadius.md).stroke(Color.hiveBorder))

                        Button("Save") {
                            Task { await vm.saveProfile(userId: userId) }
                        }
                        .buttonStyle(HivePrimaryButtonStyle())
                    }
                    .padding(.horizontal, HiveSpacing.md)
                } else if let bio = vm.user?.bio, !bio.isEmpty {
                    Text(bio)
                        .font(.hiveBody)
                        .foregroundStyle(Color.hiveTextMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, HiveSpacing.md)
                }

                if !isOwnProfile {
                    Button("Message") {
                        // Start conversation
                    }
                    .buttonStyle(HivePrimaryButtonStyle())
                    .padding(.horizontal, HiveSpacing.lg)
                }

                Divider()

                // Listings
                if !vm.listings.isEmpty {
                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("Listings")
                            .font(.hiveH3)
                            .padding(.horizontal, HiveSpacing.md)

                        LazyVGrid(
                            columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                            spacing: 2
                        ) {
                            ForEach(vm.listings) { listing in
                                NavigationLink(value: AppRoute.listingDetail(id: listing.id)) {
                                    CachedAsyncImage(url: URL(string: listing.images.first ?? ""))
                                        .frame(height: 120)
                                        .clipped()
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(isOwnProfile ? "My Profile" : (vm.user?.fullName ?? "Profile"))
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.hiveBackground)
        .toolbar {
            if isOwnProfile {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(vm.isEditing ? "Cancel" : "Edit") {
                        vm.isEditing.toggle()
                        if !vm.isEditing { vm.draftBio = vm.user?.bio ?? "" }
                    }
                }
            }
        }
        .task { await vm.load(userId: userId) }
        .hiveToast($vm.error)
    }
}

#Preview {
    NavigationStack {
        ProfileView(userId: "preview")
    }
    .environment(AuthManager())
}
