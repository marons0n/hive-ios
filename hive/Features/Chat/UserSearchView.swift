import SwiftUI

struct UserSearchView: View {
    @State private var query = ""
    @State private var results: [SearchUser] = []
    @State private var isLoading = false
    @State private var error: String?
    var onSelect: (SearchUser) -> Void

    struct SearchResult: Codable {
        let content: [SearchUser]
    }

    var body: some View {
        NavigationStack {
            List(results) { user in
                Button {
                    onSelect(user)
                } label: {
                    HStack(spacing: HiveSpacing.sm) {
                        AvatarImage(url: user.profilePicture, size: 40)
                        Text(user.name)
                            .font(.hiveBodySemibold)
                    }
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
            .overlay {
                if results.isEmpty && !query.isEmpty && !isLoading {
                    ContentUnavailableView.search(text: query)
                }
            }
            .navigationTitle("New Message")
            .searchable(text: $query, prompt: "Search users...")
            .onChange(of: query) { _, q in
                Task { await search(q: q) }
            }
        }
        .hiveToast($error)
    }

    private func search(q: String) async {
        guard !q.trimmed.isEmpty else { results = []; return }
        isLoading = true
        defer { isLoading = false }
        do {
            let result: SearchResult = try await APIClient.shared.get(
                Endpoint.userSearch,
                queryItems: [URLQueryItem(name: "q", value: q)]
            )
            results = result.content
        } catch {
            self.error = error.localizedDescription
        }
    }
}
