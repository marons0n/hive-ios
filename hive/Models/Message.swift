import Foundation

struct MessageItem: Codable, Identifiable {
    let id: String
    let conversationId: String
    let senderId: String
    let senderName: String
    let content: String
    let isRead: Bool
    let createdAt: Date
    let type: String        // "text" or "offer"
    let offerId: String?
}

struct SendMessageRequest: Codable {
    let content: String
}

struct MessagesPage: Codable {
    let content: [MessageItem]
    let totalElements: Int
}

struct UnreadCountResponse: Codable {
    let count: Int
}
