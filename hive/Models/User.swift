import Foundation

// MARK: - App User (from /users/me)
struct AppUser: Codable, Identifiable {
    let id: String
    let email: String
    let firstName: String
    let lastName: String
    let university: String?
    let graduationYear: Int?
    let phoneNumber: String?
    let profilePictureUrl: String?
    let bio: String?
    let rating: Double
    let totalReviews: Int
    let isActive: Bool
    let expoPushToken: String?
    let createdAt: Date
    let updatedAt: Date

    var fullName: String { "\(firstName) \(lastName)" }
}

// MARK: - Public User Profile
struct PublicUser: Codable, Identifiable {
    let id: String
    let firstName: String
    let lastName: String
    let university: String?
    let profilePicture: String?
    let bio: String?
    let rating: Double
    let totalReviews: Int
    let memberSince: Date

    var fullName: String { "\(firstName) \(lastName)" }
}

// MARK: - User Search Result
struct SearchUser: Codable, Identifiable {
    let id: String
    let name: String
    let profilePicture: String?
}

// MARK: - Update User Request
struct UpdateUserRequest: Codable {
    var firstName: String?
    var lastName: String?
    var university: String?
    var graduationYear: Int?
    var phoneNumber: String?
    var profilePictureUrl: String?
    var bio: String?
    var expoPushToken: String?
}

// MARK: - Supabase Auth Responses
struct SupabaseAuthResponse: Codable {
    let accessToken: String?
    let tokenType: String?
    let expiresIn: Int?
    let refreshToken: String?
    let user: SupabaseUser?
    // Used for signup when email confirmation is needed
    let session: SupabaseSession?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
        case refreshToken = "refresh_token"
        case user
        case session
    }
}

struct SupabaseSession: Codable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let refreshToken: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
        case refreshToken = "refresh_token"
    }
}

struct SupabaseUser: Codable {
    let id: String
    let email: String?
}

struct SupabaseSignUpResponse: Codable {
    let user: SupabaseUser?
    let session: SupabaseSession?
}

// MARK: - Backend user envelope
struct UserEnvelope: Codable {
    let user: AppUser
}
