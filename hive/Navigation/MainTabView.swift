import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home

    enum Tab: CaseIterable {
        case home, selling, search, chat, account

        var title: String {
            switch self {
            case .home:    return "Home"
            case .selling: return "Selling"
            case .search:  return "Search"
            case .chat:    return "Chat"
            case .account: return "Account"
            }
        }

        var iconName: String {
            switch self {
            case .home:    return "house"
            case .selling: return "tag"
            case .search:  return "magnifyingglass"
            case .chat:    return "bubble.left.and.bubble.right"
            case .account: return "person.circle"
            }
        }

        var selectedIconName: String {
            switch self {
            case .home:    return "house.fill"
            case .selling: return "tag.fill"
            case .search:  return "magnifyingglass"
            case .chat:    return "bubble.left.and.bubble.right.fill"
            case .account: return "person.circle.fill"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                NavigationStack {
                    HomeView()
                        .navigationDestination(for: AppRoute.self) { route in
                            routeDestination(route)
                        }
                }
                .tag(Tab.home)

                NavigationStack {
                    SellingView()
                        .navigationDestination(for: AppRoute.self) { route in
                            routeDestination(route)
                        }
                }
                .tag(Tab.selling)

                NavigationStack {
                    SearchView()
                        .navigationDestination(for: AppRoute.self) { route in
                            routeDestination(route)
                        }
                }
                .tag(Tab.search)

                NavigationStack {
                    ConversationListView()
                        .navigationDestination(for: AppRoute.self) { route in
                            routeDestination(route)
                        }
                }
                .tag(Tab.chat)

                NavigationStack {
                    AccountView()
                        .navigationDestination(for: AppRoute.self) { route in
                            routeDestination(route)
                        }
                }
                .tag(Tab.account)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HiveTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }

    @ViewBuilder
    private func routeDestination(_ route: AppRoute) -> some View {
        switch route {
        case .listingDetail(let id):
            ListingDetailView(listingId: id)
        case .editListing(let id):
            EditListingView(listingId: id)
        case .profile(let userId):
            ProfileView(userId: userId)
        case .messageThread(let conversationId):
            MessageThreadView(conversationId: conversationId)
        case .userListings(let userId):
            UserListingsView(userId: userId)
        }
    }
}

// Stub for user listings — will be part of profile feature
struct UserListingsView: View {
    let userId: String
    var body: some View {
        ProfileView(userId: userId)
    }
}

#Preview {
    MainTabView()
        .environment(AuthManager())
}
