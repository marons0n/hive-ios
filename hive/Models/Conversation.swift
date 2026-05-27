import Foundation

struct ConversationUser: Codable, Identifiable {
    let id: String
    let name: String
    let profilePicture: String?
}

struct ConversationItem: Codable, Identifiable {
    let id: String
    let otherUser: ConversationUser
    let lastMessage: String?
    let lastMessageAt: Date?
    let unreadCount: Int
    let createdAt: Date
}

struct ConversationsPage: Codable {
    let content: [ConversationItem]
    let totalElements: Int
    let totalUnreadCount: Int?
}

struct CreateConversationRequest: Codable {
    let otherUserId: String
}

// CreateOrGet returns a ConversationItem directly
typealias ConversationResponse = ConversationItem
