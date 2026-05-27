import SwiftUI

struct MessageThreadView: View {
    let conversationId: String
    var otherUserName: String = "Chat"

    @State private var vm = MessageThreadViewModel()
    @State private var messageText = ""
    @Environment(AuthManager.self) private var authManager
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(vm.messages) { message in
                            if message.type == "offer", let offerId = message.offerId {
                                OfferCardView(
                                    offerId: offerId,
                                    currentUserId: authManager.currentUser?.id ?? ""
                                )
                                .padding(.horizontal, HiveSpacing.md)
                                .id(message.id)
                            } else {
                                MessageBubble(
                                    message: message,
                                    isOwn: message.senderId == authManager.currentUser?.id
                                )
                                .id(message.id)
                            }
                        }
                    }
                    .padding(.vertical, HiveSpacing.sm)
                }
                .onChange(of: vm.messages.count) {
                    if let last = vm.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            Divider()

            // Input bar
            HStack(spacing: HiveSpacing.sm) {
                TextField("Message...", text: $messageText, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.hiveSurface)
                    .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
                    .overlay(
                        RoundedRectangle(cornerRadius: HiveRadius.pill)
                            .stroke(Color.hiveBorder, lineWidth: 1)
                    )
                    .focused($isInputFocused)

                Button {
                    let text = messageText
                    messageText = ""
                    Task { await vm.sendMessage(text, conversationId: conversationId) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(messageText.trimmed.isEmpty ? Color.hiveBorder : Color.hiveAccent)
                }
                .disabled(messageText.trimmed.isEmpty)
            }
            .padding(.horizontal, HiveSpacing.md)
            .padding(.vertical, HiveSpacing.sm)
            .background(Color.hiveBackground)
        }
        .navigationTitle(otherUserName)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.hiveBackground)
        .task { await vm.load(conversationId: conversationId) }
        .onAppear { vm.startPolling(conversationId: conversationId) }
        .onDisappear { vm.stopPolling() }
        .hiveToast($vm.error)
    }
}

struct MessageBubble: View {
    let message: MessageItem
    let isOwn: Bool

    var body: some View {
        HStack {
            if isOwn { Spacer(minLength: 60) }

            VStack(alignment: isOwn ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.hiveBody)
                    .foregroundStyle(isOwn ? .black : Color.hiveTextPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isOwn ? Color.hiveAccent : Color.hiveSurface)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                Text(message.createdAt.formatted(.relative(presentation: .named)))
                    .font(.hiveCaption)
                    .foregroundStyle(Color.hiveTextMuted)
            }

            if !isOwn { Spacer(minLength: 60) }
        }
        .padding(.horizontal, HiveSpacing.md)
    }
}
