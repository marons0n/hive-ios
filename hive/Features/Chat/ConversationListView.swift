import SwiftUI

struct ConversationListView: View {
    @State private var conversations: [ConversationItem] = []
    @State private var isLoading = false
    @State private var error: String?
    @State private var showUserSearch = false

    var body: some View {
        Group {
            if isLoading && conversations.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if conversations.isEmpty {
                ContentUnavailableView(
                    "No Messages",
                    systemImage: "bubble.left.and.bubble.right",
                    description: Text("Start a conversation with a seller.")
                )
            } else {
                List(conversations) { conv in
                    NavigationLink(value: AppRoute.messageThread(conversationId: conv.id)) {
                        ConversationRow(conv: conv)
                    }
                    .listRowBackground(Color.hiveSurface)
                }
                .listStyle(.plain)
                .background(Color.hiveBackground)
                .refreshable { await load() }
            }
        }
        .navigationTitle("Messages")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showUserSearch = true
                } label: {
                    Image(systemName: "square.and.pencil")
                }
            }
        }
        .task { await load() }
        .hiveToast($error)
        .sheet(isPresented: $showUserSearch) {
            UserSearchView { user in
                showUserSearch = false
                Task { await startConversation(with: user) }
            }
        }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let page: ConversationsPage = try await APIClient.shared.get(Endpoint.conversations)
            conversations = page.content
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func startConversation(with user: SearchUser) async {
        do {
            let req = CreateConversationRequest(otherUserId: user.id)
            let conv: ConversationItem = try await APIClient.shared.post(Endpoint.conversations, body: req)
            if !conversations.contains(where: { $0.id == conv.id }) {
                conversations.insert(conv, at: 0)
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}

struct ConversationRow: View {
    let conv: ConversationItem

    var body: some View {
        HStack(spacing: HiveSpacing.md) {
            AvatarImage(url: conv.otherUser.profilePicture, size: 48)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(conv.otherUser.name)
                        .font(.hiveBodySemibold)
                    Spacer()
                    if let date = conv.lastMessageAt {
                        Text(date.formatted(.relative(presentation: .named)))
                            .font(.hiveCaption)
                            .foregroundStyle(Color.hiveTextMuted)
                    }
                }

                HStack {
                    Text(conv.lastMessage ?? "Start a conversation")
                        .font(.hiveSmall)
                        .foregroundStyle(conv.unreadCount > 0 ? Color.hiveTextPrimary : Color.hiveTextMuted)
                        .lineLimit(1)
                    Spacer()
                    if conv.unreadCount > 0 {
                        Text("\(conv.unreadCount)")
                            .font(.hiveCaptionSemibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color.hiveAccent)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        ConversationListView()
    }
    .environment(AuthManager())
}
