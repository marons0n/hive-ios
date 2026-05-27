# Hive Mobile — React Native to Swift Migration Guide

## Table of Contents

1. [App Overview](#1-app-overview)
2. [Current Architecture Summary](#2-current-architecture-summary)
3. [Swift/SwiftUI Project Structure](#3-swiftui-project-structure)
4. [Navigation Architecture](#4-navigation-architecture)
5. [State Management](#5-state-management)
6. [Networking & API Layer](#6-networking--api-layer)
7. [Authentication & Session Management](#7-authentication--session-management)
8. [Screen-by-Screen Migration Guide](#8-screen-by-screen-migration-guide)
   - [Splash / Auth](#81-splash--auth-screen)
   - [Home Feed](#82-home-feed)
   - [Listing Detail](#83-listing-detail)
   - [Create Listing](#84-create-listing)
   - [Search](#85-search)
   - [Chat & Messaging](#86-chat--messaging)
   - [Account & Profile](#87-account--profile)
   - [Favorites](#88-favorites)
9. [Theming & Design System](#9-theming--design-system)
10. [Components & Reusables](#10-components--reusables)
11. [UX/UI Documentation](#11-uxui-documentation)
12. [UX/UI Improvement Recommendations](#12-uxui-improvement-recommendations)
13. [Swift-Specific Best Practices](#13-swift-specific-best-practices)

---

## 1. App Overview

**Hive** is a peer-to-peer campus marketplace for Lehigh University students. Users can list items or services for sale or trade, browse a personalized feed, chat with other students, and make buy/trade offers directly in-app.

**Core Features:**
- Email-gated auth (Lehigh `@lehigh.edu` domain only)
- 5-tab navigation: Home, Selling, Search, Chat, Account
- Listing creation with multi-photo upload and category tagging
- Buy/trade offer system integrated into chat
- Favorites, recently viewed, and a "For You" personalized feed
- Push notifications for messages and offers

---

## 2. Current Architecture Summary

| Concern | React Native Implementation |
|---|---|
| Framework | Expo (managed workflow) |
| Routing | Expo Router (file-based) |
| State | React Context + `useState` |
| Networking | Custom `fetch` wrapper (`/lib/api.ts`) |
| Secure Storage | `expo-secure-store` |
| Styling | `StyleSheet.create()` with a custom theme |
| Fonts | Satoshi (custom) |
| Images | `expo-image-picker`, inline `<Image>` |
| Animations | `react-native-reanimated` |
| Notifications | `expo-notifications` |
| Icons | SF Symbols via `expo-symbols` |

---

## 3. SwiftUI Project Structure

The recommended project layout mirrors the existing mental model but uses Swift conventions.

```
Hive/
├── HiveApp.swift                  # App entry point (@main)
├── ContentView.swift              # Auth gate (splash vs. main tabs)
│
├── Core/
│   ├── Network/
│   │   ├── APIClient.swift        # URLSession wrapper
│   │   ├── Endpoints.swift        # Enum of all API routes
│   │   └── APIError.swift         # Custom error types
│   ├── Auth/
│   │   ├── AuthManager.swift      # ObservableObject — session/user state
│   │   └── KeychainService.swift  # Secure token storage
│   ├── Theme/
│   │   ├── Color+Hive.swift       # Brand color extensions
│   │   ├── Font+Hive.swift        # Satoshi font extensions
│   │   └── HiveTheme.swift        # Spacing, radius, shadow constants
│   └── Extensions/
│       ├── View+Modifiers.swift   # Reusable view modifiers
│       └── String+Validation.swift
│
├── Models/
│   ├── User.swift
│   ├── Listing.swift
│   ├── Offer.swift
│   ├── Conversation.swift
│   ├── Message.swift
│   ├── Category.swift
│   └── Favorite.swift
│
├── Features/
│   ├── Auth/
│   │   ├── SplashView.swift
│   │   ├── LoginView.swift
│   │   ├── SignUpView.swift        # Multi-step flow
│   │   └── ForgotPasswordView.swift
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── HomeViewModel.swift
│   │   ├── CategoryPillRow.swift
│   │   └── ListingCard.swift
│   ├── Listing/
│   │   ├── ListingDetailView.swift
│   │   ├── ListingDetailViewModel.swift
│   │   ├── CreateListingView.swift
│   │   ├── CreateListingViewModel.swift
│   │   ├── EditListingView.swift
│   │   └── ImageCarouselView.swift
│   ├── Search/
│   │   ├── SearchView.swift
│   │   └── SearchViewModel.swift
│   ├── Chat/
│   │   ├── ConversationListView.swift
│   │   ├── MessageThreadView.swift
│   │   ├── MessageThreadViewModel.swift
│   │   ├── OfferCardView.swift
│   │   └── UserSearchView.swift
│   ├── Selling/
│   │   ├── SellingView.swift
│   │   └── SellingViewModel.swift
│   └── Account/
│       ├── AccountView.swift
│       ├── ProfileView.swift
│       ├── ProfileViewModel.swift
│       └── FavoritesView.swift
│
└── Components/
    ├── HiveTabBar.swift            # Custom floating tab bar
    ├── HiveButton.swift
    ├── HiveTextField.swift
    ├── AsyncImageView.swift        # Cached image loader
    ├── OfferCard.swift
    ├── ProgressStepBar.swift
    └── HiveToast.swift
```

---

## 4. Navigation Architecture

### Current (Expo Router)
File-based routing with dynamic segments (`[id]`), tab groups `(tabs)`, and imperative navigation via `router.push()`.

### Swift Equivalent: NavigationStack + TabView

Use `NavigationStack` (iOS 16+) inside each tab for full stack navigation with type-safe routing via `NavigationPath` and `navigationDestination`.

```swift
// HiveApp.swift
@main
struct HiveApp: App {
    @StateObject private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
        }
    }
}

// ContentView.swift — auth gate
struct ContentView: View {
    @EnvironmentObject var authManager: AuthManager

    var body: some View {
        if authManager.isAuthenticated {
            MainTabView()
        } else {
            SplashView()
        }
    }
}
```

```swift
// MainTabView.swift
struct MainTabView: View {
    @State private var selectedTab: Tab = .home

    enum Tab { case home, selling, search, chat, account }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                NavigationStack { HomeView() }.tag(Tab.home)
                NavigationStack { SellingView() }.tag(Tab.selling)
                NavigationStack { SearchView() }.tag(Tab.search)
                NavigationStack { ConversationListView() }.tag(Tab.chat)
                NavigationStack { AccountView() }.tag(Tab.account)
            }
            .tabViewStyle(.page(indexDisplayMode: .never)) // or default

            HiveTabBar(selectedTab: $selectedTab)          // floating custom bar
        }
        .ignoresSafeArea(.keyboard)
    }
}
```

### Type-Safe Deep Linking

Define a `Route` enum and use `navigationDestination(for:)` to handle all pushes declaratively — no string-based routing.

```swift
enum AppRoute: Hashable {
    case listingDetail(id: String)
    case editListing(id: String)
    case profile(userId: String)
    case messageThread(conversationId: String)
    case userListings(userId: String)
}

// Inside a NavigationStack
.navigationDestination(for: AppRoute.self) { route in
    switch route {
    case .listingDetail(let id):   ListingDetailView(listingId: id)
    case .editListing(let id):     EditListingView(listingId: id)
    case .profile(let userId):     ProfileView(userId: userId)
    case .messageThread(let id):   MessageThreadView(conversationId: id)
    case .userListings(let id):    UserListingsView(userId: id)
    }
}
```

### Sheets & Modals

Use `.sheet()` and `.fullScreenCover()` for the flows currently rendered as animated bottom sheets (auth forms, offer panels).

---

## 5. State Management

### Current (React Context)
`UserContext` is a single React Context holding the authenticated user, exposed app-wide via a provider.

### Swift Equivalent: `@Observable` / `ObservableObject`

Use `@Observable` (iOS 17+) or `ObservableObject` + `@StateObject`/`@EnvironmentObject` for the same pattern. Prefer `@Observable` for new code — it is more performant and requires less boilerplate.

```swift
// Core/Auth/AuthManager.swift
@Observable
final class AuthManager {
    var currentUser: User?
    var isAuthenticated: Bool { currentUser != nil }
    private(set) var isLoading = false

    func refreshUser() async {
        isLoading = true
        defer { isLoading = false }
        currentUser = try? await APIClient.shared.get("/users/me")
    }

    func logout() async {
        try? await APIClient.shared.post("/auth/logout", body: EmptyBody())
        KeychainService.shared.deleteSession()
        currentUser = nil
    }
}
```

### Screen-Level ViewModels

Each screen gets its own `@Observable` ViewModel. This replaces the mix of `useState` + `useEffect` + inline API calls in the React components.

```swift
// Features/Home/HomeViewModel.swift
@Observable
final class HomeViewModel {
    var listings: [Listing] = []
    var categories: [Category] = []
    var selectedCategories: Set<String> = []
    var recentlyViewed: [Listing] = []
    var isLoading = false
    var error: Error?

    func loadFeed() async { ... }
    func toggleCategory(_ id: String) { ... }
    func refresh() async { ... }
}
```

### Data Flow Summary

```
HiveApp
 └─ AuthManager (@Observable, injected via environment)
     └─ MainTabView
         └─ HomeView
             └─ HomeViewModel (@State, owned by view)
```

---

## 6. Networking & API Layer

### Current
A thin `fetch` wrapper at `/lib/api.ts` with methods `get`, `post`, `put`, `patch`, `delete`, `upload`. Base URL from env var. Cookies are sent on every request.

### Swift Equivalent: `APIClient` with `async/await`

```swift
// Core/Network/APIClient.swift
final class APIClient {
    static let shared = APIClient()
    private let session: URLSession
    private let baseURL = URL(string: "https://api.hive.com/api/v1")!

    private init() {
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        session = URLSession(configuration: config)
    }

    func get<T: Decodable>(_ path: String) async throws -> T {
        let request = URLRequest(url: baseURL.appending(path: path))
        return try await execute(request)
    }

    func post<Body: Encodable, T: Decodable>(_ path: String, body: Body) async throws -> T {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "POST"
        request.httpBody = try JSONEncoder().encode(body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return try await execute(request)
    }

    func upload(_ path: String, images: [UIImage]) async throws -> [String] {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "POST"
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = buildMultipartBody(images: images, boundary: boundary)
        let response: [String] = try await execute(request)
        return response
    }

    private func execute<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401 { throw APIError.unauthorized }
            throw APIError.httpError(statusCode: http.statusCode)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
```

### Endpoints Enum

Centralise all routes to avoid magic strings:

```swift
enum Endpoint {
    static func listing(_ id: String) -> String { "/listings/\(id)" }
    static func messages(_ conversationId: String) -> String { "/conversations/\(conversationId)/messages" }
    static let currentUser = "/users/me"
    static let login = "/auth/login"
    // ...
}
```

### Polling (Messages)

Replace the `setInterval` 3-second poll with a Swift `AsyncStream` or a simple `Task` loop:

```swift
func startPolling() {
    pollingTask = Task {
        while !Task.isCancelled {
            await loadMessages()
            try? await Task.sleep(for: .seconds(3))
        }
    }
}

func stopPolling() {
    pollingTask?.cancel()
}
```

Prefer upgrading to WebSockets (`URLSessionWebSocketTask`) for real-time messaging instead of polling — it removes the 3-second lag and reduces server load significantly.

---

## 7. Authentication & Session Management

### Current
`expo-secure-store` stores a session cookie/token. `UserContext` loads the user on app start. A `401` response triggers a logout.

### Swift Implementation

```swift
// Core/Auth/KeychainService.swift
final class KeychainService {
    static let shared = KeychainService()
    private let sessionKey = "hive_session"

    func saveSession(_ token: String) {
        let data = token.data(using: .utf8)!
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: sessionKey,
            kSecValueData: data,
            kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func loadSession() -> String? { ... }
    func deleteSession() { ... }
}
```

**Session cookie handling:** iOS `URLSession` shares a `HTTPCookieStorage` automatically when using the shared or a configured session. For server-set cookies, no manual token management is needed — the cookie jar handles it.

**On 401:** Intercept in `APIClient.execute()`, throw `APIError.unauthorized`, catch in `AuthManager`, and set `currentUser = nil` to trigger the auth gate.

---

## 8. Screen-by-Screen Migration Guide

### 8.1 Splash / Auth Screen

**Current behavior:**
- Animated Hive logo at top
- Bottom sheet slides up with Sign In / Create Account / Guest options
- Multi-step sign-up: student confirm → email → personal info → password → verify → welcome
- Forgot password: 3-step (email → 6-digit code → new password)
- Email locked to `@lehigh.edu`

**Swift approach:**

Use a `ZStack` with the logo fixed at the top and a presentation detent sheet for the auth forms. SwiftUI's `.presentationDetents([.medium, .large])` and `.presentationDragIndicator(.visible)` replicate the bottom sheet without third-party libraries.

```swift
struct SplashView: View {
    @State private var showAuthSheet = false
    @State private var authFlow: AuthFlow = .options

    enum AuthFlow { case options, login, signUp, forgotPassword }

    var body: some View {
        ZStack {
            Color.hiveBackground.ignoresSafeArea()
            AnimatedHiveLogo()
            VStack {
                Spacer()
                Button("Get Started") { showAuthSheet = true }
                    .buttonStyle(HivePrimaryButton())
            }
        }
        .sheet(isPresented: $showAuthSheet) {
            AuthSheetView(flow: $authFlow)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}
```

For the multi-step sign-up, use a `TabView` with `.tabViewStyle(.page(indexDisplayMode: .never))` driven by a step index — this gives the swipe-between-pages feel with no third-party library.

```swift
struct SignUpView: View {
    @StateObject private var vm = SignUpViewModel()

    var body: some View {
        VStack {
            StepProgressBar(current: vm.step, total: 6)
            TabView(selection: $vm.step) {
                StudentConfirmStep().tag(0)
                EmailStep().tag(1)
                PersonalInfoStep().tag(2)
                PasswordStep().tag(3)
                VerifyEmailStep().tag(4)
                WelcomeStep().tag(5)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: vm.step)

            HivePrimaryButton("Continue", enabled: vm.canAdvance) {
                vm.advance()
            }
        }
    }
}
```

---

### 8.2 Home Feed

**Current behavior:**
- Animated logo in header with pull-to-refresh
- Horizontal scrolling category pill filters (toggle on/off, multi-select)
- "Recently Viewed" horizontal carousel
- "For You" masonry/grid feed with inline image carousels per listing card

**Swift approach:**

```swift
struct HomeView: View {
    @State private var vm = HomeViewModel()

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                // Category pills — horizontal ScrollView
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(vm.categories) { category in
                                CategoryPill(
                                    category: category,
                                    isSelected: vm.selectedCategories.contains(category.id)
                                ) {
                                    vm.toggleCategory(category.id)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }

                // Recently viewed
                Section("Recently Viewed") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack { ForEach(vm.recentlyViewed) { ListingCard($0) } }
                    }
                }

                // For You grid — two-column
                Section("For You") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(vm.listings) { ListingCard($0) }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .refreshable { await vm.refresh() }     // native pull-to-refresh
        .task { await vm.loadFeed() }
    }
}
```

**Key improvements over RN:**
- `LazyVGrid` and `LazyHStack` only render visible cells — far more efficient than RN's `FlatList` equivalent
- `.refreshable {}` is a native async-compatible pull-to-refresh
- `.task {}` automatically cancels the async work if the view disappears

---

### 8.3 Listing Detail

**Current behavior:**
- Full-screen image carousel with page dot indicator
- Floating back/favorite/share buttons overlaid on image
- Seller card with avatar, username, "Message" button
- Buy and Trade CTA buttons
- Expandable offer panels for price input / trade category selection
- Delete confirmation (iOS Alert)
- Reports recently viewed

**Swift approach:**

```swift
struct ListingDetailView: View {
    let listingId: String
    @State private var vm = ListingDetailViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ImageCarousel(images: vm.listing?.images ?? [])
                        .frame(height: 340)

                    ListingInfoSection(listing: vm.listing)
                    SellerCard(user: vm.listing?.seller) { vm.openChat() }
                    OfferSection(vm: vm)
                }
            }
            .ignoresSafeArea(edges: .top)

            // Floating header buttons
            HStack {
                CircleIconButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                CircleIconButton(systemName: vm.isFavorited ? "heart.fill" : "heart") {
                    Task { await vm.toggleFavorite() }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 56)
        }
        .navigationBarHidden(true)
        .task { await vm.load(listingId: listingId) }
        .alert("Delete listing?", isPresented: $vm.showDeleteConfirm) {
            Button("Delete", role: .destructive) { Task { await vm.delete() } }
            Button("Cancel", role: .cancel) {}
        }
    }
}
```

Image carousel using `TabView` with `.tabViewStyle(.page())`:

```swift
struct ImageCarousel: View {
    let images: [String]
    @State private var currentIndex = 0

    var body: some View {
        TabView(selection: $currentIndex) {
            ForEach(images.indices, id: \.self) { i in
                AsyncImage(url: URL(string: images[i])) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.hiveBackground
                }
                .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .clipShape(Rectangle())
    }
}
```

---

### 8.4 Create Listing

**Current behavior:**
- 4-step wizard with a progress bar at top
- Step 1: Title (100 char limit), description (500 char limit), category multi-select
- Step 2: Item vs. Service toggle, Sale and/or Trade toggles
- Step 3: Price field (if sale) and/or trade categories (if trade)
- Step 4: Photo picker (up to 10 images), preview grid, remove individual photos
- `canGoNext` validation per step
- Submits then navigates away

**Swift approach:**

```swift
struct CreateListingView: View {
    @StateObject private var vm = CreateListingViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ProgressStepBar(current: vm.step, total: 4)
                    .padding()

                TabView(selection: $vm.step) {
                    TitleDescriptionStep(vm: vm).tag(0)
                    ListingTypeStep(vm: vm).tag(1)
                    PricingStep(vm: vm).tag(2)
                    PhotosStep(vm: vm).tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: vm.step)

                Divider()
                HStack {
                    if vm.step > 0 {
                        Button("Back") { vm.back() }
                            .buttonStyle(HiveSecondaryButton())
                    }
                    Spacer()
                    Button(vm.step == 3 ? "Post" : "Next") {
                        Task { await vm.advance() }
                    }
                    .buttonStyle(HivePrimaryButton())
                    .disabled(!vm.canAdvance)
                }
                .padding()
            }
            .navigationTitle("New Listing")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
```

Photo picker using `PhotosUI` (no third-party dependency):

```swift
import PhotosUI

struct PhotosStep: View {
    @ObservedObject var vm: CreateListingViewModel
    @State private var pickerItems: [PhotosPickerItem] = []

    var body: some View {
        VStack {
            PhotosPicker(
                selection: $pickerItems,
                maxSelectionCount: 10,
                matching: .images
            ) {
                Label("Add Photos", systemImage: "photo.badge.plus")
            }
            .onChange(of: pickerItems) { vm.loadPhotos(from: pickerItems) }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                ForEach(vm.selectedImages.indices, id: \.self) { i in
                    Image(uiImage: vm.selectedImages[i])
                        .resizable().scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipped()
                        .overlay(alignment: .topTrailing) {
                            Button { vm.removePhoto(at: i) } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.white)
                            }
                        }
                }
            }
        }
    }
}
```

---

### 8.5 Search

**Current behavior:**
- Search bar at top, debounced 250ms
- Results displayed in a list as listing cards
- Empty state when no results

**Swift approach:**

Use the native `.searchable()` modifier on `NavigationStack`. Debounce using Combine or the `onChange` + `Task.sleep` pattern:

```swift
struct SearchView: View {
    @State private var vm = SearchViewModel()
    @State private var query = ""

    var body: some View {
        List(vm.results) { listing in
            NavigationLink(value: AppRoute.listingDetail(id: listing.id)) {
                ListingRowView(listing: listing)
            }
        }
        .navigationTitle("Search")
        .searchable(text: $query, prompt: "Search listings...")
        .onChange(of: query) { _, newValue in
            Task { await vm.search(query: newValue) }
        }
        .overlay {
            if vm.results.isEmpty && !query.isEmpty {
                ContentUnavailableView.search(text: query)  // iOS 17 built-in empty state
            }
        }
    }
}
```

Debounce in the ViewModel:

```swift
func search(query: String) async {
    guard !query.isEmpty else { results = []; return }
    searchTask?.cancel()
    searchTask = Task {
        try? await Task.sleep(for: .milliseconds(250))
        guard !Task.isCancelled else { return }
        results = try await APIClient.shared.get("/listings?q=\(query)")
    }
}
```

---

### 8.6 Chat & Messaging

**Current behavior:**
- Conversation list with unread count badges
- Message thread view with keyboard-aware scroll
- Offer cards rendered inline in the message list
- 3-second poll for new messages
- Auto-scroll to bottom on new message
- Mark as read on screen focus

**Swift approach:**

```swift
struct MessageThreadView: View {
    let conversationId: String
    @State private var vm = MessageThreadViewModel()
    @State private var messageText = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(vm.messages) { message in
                            if message.type == .offer {
                                OfferCardView(offer: message.offer!)
                            } else {
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                    }
                    .padding()
                }
                .onChange(of: vm.messages.count) {
                    if let last = vm.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            MessageInputBar(text: $messageText, focused: $isInputFocused) {
                Task { await vm.sendMessage(messageText); messageText = "" }
            }
        }
        .navigationTitle(vm.otherParticipantName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.loadMessages(conversationId: conversationId) }
        .onAppear { vm.startPolling() }
        .onDisappear { vm.stopPolling() }
    }
}
```

---

### 8.7 Account & Profile

**Current behavior:**
- Account tab: menu list with navigation links (Profile, Favorites, My Listings, etc.)
- Profile screen: view/edit mode, avatar upload, bio, graduation year, listings preview
- Non-own profiles show a "Message" button
- Logout in the account menu

**Swift approach:**

```swift
struct ProfileView: View {
    let userId: String
    @State private var vm = ProfileViewModel()
    @EnvironmentObject var authManager: AuthManager

    var isOwnProfile: Bool { userId == authManager.currentUser?.id }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ProfileHeader(
                    user: vm.user,
                    isEditing: $vm.isEditing,
                    onAvatarTap: { vm.showImagePicker = true }
                )

                if !isOwnProfile {
                    Button("Message") { Task { await vm.openConversation() } }
                        .buttonStyle(HivePrimaryButton())
                }

                if isOwnProfile && vm.isEditing {
                    BioEditField(text: $vm.draftBio)
                    Button("Save") { Task { await vm.saveProfile() } }
                        .buttonStyle(HivePrimaryButton())
                }

                ListingsPreviewGrid(listings: vm.listings)
            }
            .padding()
        }
        .toolbar {
            if isOwnProfile {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(vm.isEditing ? "Done" : "Edit") {
                        vm.isEditing.toggle()
                    }
                }
            }
        }
        .photosPicker(isPresented: $vm.showImagePicker, selection: $vm.avatarPickerItem)
        .task { await vm.load(userId: userId) }
    }
}
```

---

### 8.8 Favorites

**Current behavior:**
- Grid list of favorited listings
- Tap to navigate to listing detail

**Swift approach:**

```swift
struct FavoritesView: View {
    @State private var vm = FavoritesViewModel()

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(vm.favorites) { listing in
                    NavigationLink(value: AppRoute.listingDetail(id: listing.id)) {
                        ListingCard(listing: listing)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Favorites")
        .overlay {
            if vm.favorites.isEmpty {
                ContentUnavailableView("No Favorites", systemImage: "heart", description: Text("Items you favorite will appear here."))
            }
        }
        .task { await vm.loadFavorites() }
    }
}
```

---

## 9. Theming & Design System

### Current Colors (`/constants/theme.ts`)

| Token | Value | Usage |
|---|---|---|
| Background | `#fffdf5` | App background (cream) |
| Accent / Primary | `#EEAC11` | Buttons, active states (amber) |
| Text Primary | `#000000` | Body text |
| Text Secondary | `#687076` | Captions, icons |
| Surface | `#ffffff` | Cards, sheets |
| Border | `#e0e0e0` | Dividers |

### Swift Color Extension

```swift
// Core/Theme/Color+Hive.swift
extension Color {
    static let hiveBackground  = Color(hex: "#fffdf5")
    static let hiveAccent      = Color(hex: "#EEAC11")
    static let hiveSurface     = Color.white
    static let hiveTextPrimary = Color.black
    static let hiveTextMuted   = Color(hex: "#687076")
    static let hiveBorder      = Color(hex: "#e0e0e0")
}
```

Add these to an **Asset Catalog** (`.xcassets`) with light/dark variants so the system respects Dark Mode automatically — no manual `useColorScheme()` checks in every component.

### Typography

The current app uses the **Satoshi** font family. Add the `.ttf` files to the Xcode project and register them in `Info.plist` under `UIAppFonts`.

```swift
// Core/Theme/Font+Hive.swift
extension Font {
    static let hiveH1      = Font.custom("Satoshi-Bold", size: 32)
    static let hiveH2      = Font.custom("Satoshi-SemiBold", size: 24)
    static let hiveBody    = Font.custom("Satoshi-Regular", size: 16)
    static let hiveCaption = Font.custom("Satoshi-Regular", size: 12)
}
```

### Spacing & Radius Constants

```swift
// Core/Theme/HiveTheme.swift
enum HiveSpacing {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 16
    static let lg:  CGFloat = 24
    static let xl:  CGFloat = 32
}

enum HiveRadius {
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 12
    static let lg:  CGFloat = 20
    static let pill: CGFloat = 999
}
```

---

## 10. Components & Reusables

### HivePrimaryButton

```swift
struct HivePrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hiveBody.weight(.semibold))
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isEnabled ? Color.hiveAccent : Color.hiveAccent.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
    }
}
```

### HiveTabBar (floating custom tab bar)

```swift
struct HiveTabBar: View {
    @Binding var selectedTab: MainTabView.Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTabView.Tab.allCases) { tab in
                Button {
                    selectedTab = tab
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 22, weight: selectedTab == tab ? .semibold : .regular))
                        Text(tab.title)
                            .font(.hiveCaption)
                    }
                    .foregroundStyle(selectedTab == tab ? Color.hiveAccent : Color.hiveTextMuted)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: HiveRadius.lg))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }
}
```

### AsyncImageView (with caching)

SwiftUI's built-in `AsyncImage` does not cache images between views. Use `URLCache` or a lightweight caching wrapper:

```swift
struct CachedAsyncImage: View {
    let url: URL?
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Color.hiveBackground.overlay(ProgressView())
            }
        }
        .task(id: url) {
            guard let url else { return }
            image = await ImageCache.shared.load(url)
        }
    }
}
```

---

## 11. UX/UI Documentation

### Authentication

- **Entry:** Animated logo → bottom sheet slides up with three options (Sign In, Create Account, Guest)
- **Sign Up:** 6 sequential steps gated by field validation:
  1. Student confirmation (are you a Lehigh student?)
  2. Email (enforced `@lehigh.edu` domain)
  3. Name + graduation year
  4. Password (min 7 chars)
  5. Email verification (6-digit OTP)
  6. Welcome / success screen
- **Sign In:** Email + password, straightforward
- **Forgot Password:** Email → 6-digit code → new password

### Home Feed

- **Header:** Hive logo (double-tap to refresh), no traditional nav bar
- **Category pills:** Scrollable horizontal strip, amber on active, grey on inactive, multi-select
- **Recently Viewed:** Horizontal scrolling card row
- **For You:** Two-column listing grid, each card has an inline image carousel

### Listing Detail

- **Image carousel** fills the top ~40% of the screen; page dots overlay it
- **Floating icon buttons** for back, favorite, and owner-only edit
- **Sticky buy/trade section** at bottom with expandable panels
- Offer panel animates up from the bottom when "Buy" or "Trade" is tapped

### Create Listing

- Step progress bar (4 steps) at top
- Each step is a scrollable form page
- Next/Back navigation at the bottom
- "Post" button on the final step

### Messaging

- Standard chat bubble layout (own messages right-aligned, amber; others left-aligned, light grey)
- Offer cards rendered as distinct cards in the message thread
- Keyboard-aware layout with message input pinned above keyboard

### Selling Tab

- Grid of the user's active listings
- Toggle to view inactive/sold listings
- Floating "+" button to create a new listing

### Profile

- Avatar with edit overlay (pencil icon)
- Bio text (editable inline)
- Email, university, graduation year shown in a card
- "My Listings" preview strip at the bottom
- Separate view/edit mode toggle

---

## 12. UX/UI Improvement Recommendations

### High Impact

**1. Replace polling with WebSockets in chat.**
The current 3-second poll creates a visible message delay and is server-inefficient. WebSockets would make messaging feel instant and remove the timer-driven architecture entirely.

**2. Persistent image caching.**
`AsyncImage` and the current RN `Image` component don't cache between sessions. Every feed scroll re-fetches images. Add an `NSCache`/disk-backed image cache. This will dramatically improve scroll performance and reduce data usage.

**3. Skeleton loading states.**
Currently screens show a blank or spinner while loading. Replace with skeleton placeholder cards that match the shape of the real content. This reduces perceived load time and prevents layout shift.

**4. Pull-to-refresh on all list screens.**
Only the home feed has pull-to-refresh. Add it to the Selling tab, Favorites, and the conversation list for consistent discoverability.

**5. Offer status visibility.**
Pending/accepted/declined offers are visible only in the chat thread. Add an "Offers" section to the Account tab so users can track all active offers in one place.

### Medium Impact

**6. Listing card image aspect ratio consistency.**
Images submitted by users have varying aspect ratios, which causes card height to vary in the grid and creates a visually noisy feed. Enforce a fixed aspect ratio (e.g. 4:3) with `scaledToFill` clipping on all cards.

**7. Improve empty states.**
Empty screens (no favorites, no listings, no search results) currently show nothing or a minimal message. Use `ContentUnavailableView` (iOS 17) with an icon, title, and clear call-to-action button.

**8. Category filter reset.**
There is no "Clear all" button on the category pill row. Users who apply multiple filters have to deselect each one individually. Add a visible "Clear" pill or button.

**9. Confirmation for destructive offer actions.**
Accepting or declining an offer is irreversible but has no confirmation dialog. Add an `.alert` confirmation for these actions to prevent accidental taps.

**10. Avatar upload feedback.**
Currently no visual feedback while the profile photo is being uploaded. Show an activity indicator or progress overlay on the avatar during upload.

### Low Impact / Polish

**11. Haptic feedback on offer accept/decline.**
Currently haptics are only on tab taps. Add `.notificationFeedback(.success)` on offer accept and `.notificationFeedback(.error)` on decline.

**12. Keyboard dismiss on scroll.**
On form-heavy screens (create listing, message input), scrolling should dismiss the keyboard. Add `.scrollDismissesKeyboard(.interactively)` (iOS 16+).

**13. Relative timestamps in chat.**
Messages show raw timestamps. Format these as "2m ago", "Yesterday", etc. using `RelativeDateTimeFormatter`.

**14. Dark mode support.**
The app has theme constants but the actual dark-mode branch is partially implemented. In Swift, putting all colors in an Asset Catalog with dark/light variants makes this automatic and ensures full compliance.

**15. Listing share sheet.**
Add a share button on listing detail (using `ShareLink` in SwiftUI) so users can send listings via iMessage, AirDrop, etc. This is a common user expectation for marketplace apps.

**16. Swipe-to-favorite in feed.**
Consider supporting a long-press or swipe gesture on listing cards in the home feed to quickly favorite/unfavorite without opening the detail view.

---

## 13. Swift-Specific Best Practices

### Concurrency
- Use `async/await` and `Task` everywhere instead of completion handlers
- Cancel tasks in `onDisappear` or `deinit` to avoid memory leaks and stale updates
- Use `@MainActor` on ViewModels to ensure UI updates happen on the main thread

```swift
@MainActor
@Observable
final class HomeViewModel { ... }
```

### Error Handling
- Define a typed `APIError` enum conforming to `LocalizedError`
- Present errors via `.alert(error:)` or a custom toast overlay
- Never silently swallow errors with bare `try?` in the network layer

### Memory Management
- SwiftUI views are structs — no memory management needed for views themselves
- ViewModels (classes) should be checked for retain cycles when using `Task { [weak self] in ... }`
- Use `@StateObject` (not `@ObservedObject`) when the view owns the ViewModel

### Accessibility
- All interactive elements should have `.accessibilityLabel()` set
- Use semantic colors (`.primary`, `.secondary`) as fallbacks alongside custom colors
- Test with VoiceOver enabled — the chat and offer flows have complex tap targets that need attention

### Testing
- ViewModels are plain Swift classes with no UI dependencies — write unit tests for all business logic
- Mock `APIClient` via protocol injection for ViewModel tests
- Use `XCTest` for unit tests and `XCUITest` for critical flows (login, create listing, send offer)

### Push Notifications
- Register for push in `AppDelegate.application(_:didRegisterForRemoteNotificationsWithDeviceToken:)`
- Post the device token to `/users/me/push-token` on login (matching current behavior)
- Handle notification taps by deep-linking into the relevant conversation or listing

### iPad / Larger Screens
- Use `NavigationSplitView` on iPad to show sidebar + detail column layout automatically
- The current app is phone-only but SwiftUI makes adaptive layouts straightforward from the start

---

*Document generated: 2026-05-26 | React Native source branch: `main` | Swift target: iOS 17+, SwiftUI*

