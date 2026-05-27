import Foundation
import Observation

@Observable
final class AuthManager {
    private(set) var currentUser: AppUser?
    private(set) var isLoading = false
    private(set) var authError: String?

    var isAuthenticated: Bool { currentUser != nil }

    private let api = APIClient.shared
    private let keychain = KeychainService.shared

    // MARK: - Session Restore
    func restoreSession() async {
        isLoading = true
        defer { isLoading = false }

        guard keychain.loadToken() != nil else { return }
        do {
            let envelope: UserEnvelope = try await api.get(Endpoint.me)
            currentUser = envelope.user
        } catch APIError.unauthorized {
            keychain.clearAll()
        } catch {
            // Network unavailable — keep token, don't log out
            print("Session restore error: \(error)")
        }
    }

    // MARK: - Sign In
    func signIn(email: String, password: String) async throws {
        struct SignInBody: Encodable {
            let email: String
            let password: String
        }
        let response: SupabaseAuthResponse = try await api.supabasePost(
            Endpoint.supabaseSignIn,
            body: SignInBody(email: email, password: password)
        )
        guard let token = response.accessToken else {
            throw APIError.httpError(statusCode: 400, message: "No token in response")
        }
        keychain.saveToken(token)
        if let refresh = response.refreshToken {
            keychain.saveRefreshToken(refresh)
        }
        let envelope: UserEnvelope = try await api.get(Endpoint.me)
        currentUser = envelope.user
    }

    // MARK: - Sign Up
    /// Returns true if email confirmation is required (OTP needed), false if auto-confirmed.
    func signUp(email: String, password: String) async throws -> Bool {
        struct SignUpBody: Encodable {
            let email: String
            let password: String
        }
        let response: SupabaseSignUpResponse = try await api.supabasePost(
            Endpoint.supabaseSignUp,
            body: SignUpBody(email: email, password: password)
        )
        if let session = response.session {
            // Auto-confirmed
            keychain.saveToken(session.accessToken)
            keychain.saveRefreshToken(session.refreshToken)
            return false
        }
        // Email confirmation required
        return true
    }

    /// Verify sign-up OTP. Returns true if verified successfully.
    func verifySignUpOTP(email: String, token: String) async throws {
        struct VerifyBody: Encodable {
            let type: String
            let email: String
            let token: String
        }
        let response: SupabaseAuthResponse = try await api.supabasePost(
            Endpoint.supabaseVerify,
            body: VerifyBody(type: "signup", email: email, token: token)
        )
        guard let accessToken = response.accessToken ?? response.session?.accessToken else {
            throw APIError.httpError(statusCode: 400, message: "Verification failed")
        }
        keychain.saveToken(accessToken)
        if let refresh = response.refreshToken ?? response.session?.refreshToken {
            keychain.saveRefreshToken(refresh)
        }
    }

    /// Called after OTP verified — update user profile and load current user.
    func finalizeSignUp(firstName: String, lastName: String, graduationYear: Int?) async throws {
        var req = UpdateUserRequest()
        req.firstName = firstName
        req.lastName = lastName
        req.graduationYear = graduationYear
        req.university = "Lehigh University"
        let envelope: UserEnvelope = try await api.patch(Endpoint.me, body: req)
        currentUser = envelope.user
    }

    // MARK: - Forgot Password
    func requestPasswordReset(email: String) async throws {
        struct RecoverBody: Encodable {
            let email: String
        }
        // Supabase returns 200 with empty body or a JSON
        let _: [String: String] = (try? await api.supabasePost(
            Endpoint.supabaseRecover,
            body: RecoverBody(email: email)
        )) ?? [:]
    }

    /// Verify recovery OTP. Returns the access token to use for password update.
    func verifyPasswordResetOTP(email: String, token: String) async throws -> String {
        struct VerifyBody: Encodable {
            let type: String
            let email: String
            let token: String
        }
        let response: SupabaseAuthResponse = try await api.supabasePost(
            Endpoint.supabaseVerify,
            body: VerifyBody(type: "recovery", email: email, token: token)
        )
        guard let accessToken = response.accessToken ?? response.session?.accessToken else {
            throw APIError.httpError(statusCode: 400, message: "OTP verification failed")
        }
        return accessToken
    }

    func updatePassword(newPassword: String, accessToken: String) async throws {
        struct UpdatePasswordBody: Encodable {
            let password: String
        }
        struct UpdatePasswordResponse: Codable {
            let id: String?
        }
        let _: UpdatePasswordResponse = try await api.supabasePut(
            Endpoint.supabaseUser,
            body: UpdatePasswordBody(password: newPassword),
            token: accessToken
        )
    }

    // MARK: - Sign Out
    func signOut() {
        keychain.clearAll()
        currentUser = nil
    }

    // MARK: - Refresh user
    func refreshUser() async {
        do {
            let envelope: UserEnvelope = try await api.get(Endpoint.me)
            currentUser = envelope.user
        } catch {
            print("Refresh user error: \(error)")
        }
    }
}
