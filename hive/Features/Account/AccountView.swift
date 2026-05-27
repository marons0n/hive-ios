import SwiftUI

struct AccountView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var showSignOutConfirm = false

    var user: AppUser? { authManager.currentUser }

    var body: some View {
        List {
            // Profile header
            Section {
                if let user {
                    NavigationLink(value: AppRoute.profile(userId: user.id)) {
                        HStack(spacing: HiveSpacing.md) {
                            AvatarImage(url: user.profilePictureUrl, size: 56)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.fullName)
                                    .font(.hiveBodySemibold)
                                Text(user.email)
                                    .font(.hiveCaption)
                                    .foregroundStyle(Color.hiveTextMuted)
                            }
                        }
                        .padding(.vertical, HiveSpacing.sm)
                    }
                }
            }

            Section {
                NavigationLink(value: AppRoute.profile(userId: user?.id ?? "")) {
                    AccountRow(icon: "person.circle", title: "My Profile")
                }
                NavigationLink(destination: FavoritesView()) {
                    AccountRow(icon: "heart", title: "Favorites")
                }
            }

            Section("Listings") {
                NavigationLink(destination: SellingView()) {
                    AccountRow(icon: "tag", title: "My Listings")
                }
            }

            Section {
                Button(role: .destructive) {
                    showSignOutConfirm = true
                } label: {
                    AccountRow(icon: "rectangle.portrait.and.arrow.right", title: "Sign Out", destructive: true)
                }
            }
        }
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.large)
        .listStyle(.insetGrouped)
        .background(Color.hiveBackground)
        .confirmationDialog("Sign out?", isPresented: $showSignOutConfirm) {
            Button("Sign Out", role: .destructive) {
                authManager.signOut()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct AccountRow: View {
    let icon: String
    let title: String
    var destructive = false

    var body: some View {
        HStack(spacing: HiveSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(destructive ? Color.hiveError : Color.hiveAccent)
                .frame(width: 28)
            Text(title)
                .font(.hiveBody)
                .foregroundStyle(destructive ? Color.hiveError : Color.hiveTextPrimary)
        }
    }
}

#Preview {
    NavigationStack {
        AccountView()
    }
    .environment(AuthManager())
}
