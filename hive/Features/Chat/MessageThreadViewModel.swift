import Foundation
import Observation

@Observable
final class MessageThreadViewModel {
    var messages: [MessageItem] = []
    var otherUser: ConversationUser?
    var isLoading = false
    var error: String?
    private var pollingTask: Task<Void, Never>?

    private let api = APIClient.shared

    func load(conversationId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let page: MessagesPage = try await api.get(Endpoint.conversationMessages(conversationId))
            messages = page.content
            await markRead(conversationId: conversationId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func sendMessage(_ text: String, conversationId: String) async {
        guard !text.trimmed.isEmpty else { return }
        do {
            let req = SendMessageRequest(content: text)
            let msg: MessageItem = try await api.post(Endpoint.conversationMessages(conversationId), body: req)
            messages.append(msg)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func startPolling(conversationId: String) {
        pollingTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3))
                guard !Task.isCancelled else { return }
                await loadMessages(conversationId: conversationId)
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    private func loadMessages(conversationId: String) async {
        do {
            let page: MessagesPage = try await api.get(Endpoint.conversationMessages(conversationId))
            if page.content.count != messages.count {
                messages = page.content
            }
        } catch {}
    }

    private func markRead(conversationId: String) async {
        struct Empty: Codable {}
        try? await api.patchVoid(Endpoint.markRead(conversationId), body: Empty())
    }
}
