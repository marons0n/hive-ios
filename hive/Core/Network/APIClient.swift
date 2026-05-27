import Foundation
import UIKit

final class APIClient {
    static let shared = APIClient()

    // ── Base URLs ─────────────────────────────────────────────────────────────
    let apiBaseURL    = URL(string: "http://localhost:8080/api/v1")!
    let supabaseBaseURL = URL(string: "http://127.0.0.1:54321")!
    let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { dec in
            let container = try dec.singleValueContainer()
            let str = try container.decode(String.self)
            let formats: [ISO8601DateFormatter] = [
                { let f = ISO8601DateFormatter()
                  f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                  return f }(),
                { let f = ISO8601DateFormatter()
                  f.formatOptions = [.withInternetDateTime]
                  return f }()
            ]
            for fmt in formats {
                if let date = fmt.date(from: str) { return date }
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot parse date: \(str)")
        }

        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .useDefaultKeys
    }

    // MARK: - API (Backend) Methods

    func get<T: Decodable>(_ path: String, queryItems: [URLQueryItem]? = nil) async throws -> T {
        let url = buildURL(base: apiBaseURL, path: path, queryItems: queryItems)
        var request = URLRequest(url: url)
        addAuthHeader(&request)
        return try await execute(request)
    }

    func post<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        addAuthHeader(&request)
        return try await execute(request)
    }

    func postVoid<B: Encodable>(_ path: String, body: B) async throws {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        addAuthHeader(&request)
        try await executeVoid(request)
    }

    func put<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        addAuthHeader(&request)
        return try await execute(request)
    }

    func patch<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        addAuthHeader(&request)
        return try await execute(request)
    }

    func patchVoid<B: Encodable>(_ path: String, body: B) async throws {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        addAuthHeader(&request)
        try await executeVoid(request)
    }

    func delete(_ path: String) async throws {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "DELETE"
        addAuthHeader(&request)
        try await executeVoid(request)
    }

    func upload(_ path: String, images: [UIImage]) async throws -> [String] {
        var request = URLRequest(url: buildURL(base: apiBaseURL, path: path))
        request.httpMethod = "POST"
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = buildMultipartBody(images: images, boundary: boundary)
        addAuthHeader(&request)
        let result: [String] = try await execute(request)
        return result
    }

    // MARK: - Supabase Auth Methods

    func supabasePost<B: Encodable, T: Decodable>(_ path: String, body: B, token: String? = nil) async throws -> T {
        let url = buildSupabaseURL(path: path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseAnonKey, forHTTPHeaderField: "apikey")
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        request.httpBody = try encoder.encode(body)
        return try await executeSupabase(request)
    }

    func supabasePut<B: Encodable, T: Decodable>(_ path: String, body: B, token: String) async throws -> T {
        let url = buildSupabaseURL(path: path)
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseAnonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try encoder.encode(body)
        return try await executeSupabase(request)
    }

    // MARK: - Private Helpers

    private func buildURL(base: URL, path: String, queryItems: [URLQueryItem]? = nil) -> URL {
        // Strip leading slash from path to avoid double-slash with appending(path:)
        let cleanPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        var url = base.appendingPathComponent(cleanPath)
        if let q = queryItems, !q.isEmpty {
            var comps = URLComponents(url: url, resolvingAgainstBaseURL: false)!
            comps.queryItems = q
            url = comps.url ?? url
        }
        return url
    }

    private func buildSupabaseURL(path: String) -> URL {
        // Supabase paths may include query strings e.g. /auth/v1/token?grant_type=password
        // Parse them properly via URLComponents
        guard let comps = URLComponents(string: "\(supabaseBaseURL.absoluteString)\(path)"),
              let url = comps.url else {
            return supabaseBaseURL.appendingPathComponent(path)
        }
        return url
    }

    private func addAuthHeader(_ request: inout URLRequest) {
        if let token = KeychainService.shared.loadToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }

    private func execute<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
            if http.statusCode == 401 { throw APIError.unauthorized }
            guard (200..<300).contains(http.statusCode) else {
                let msg = extractErrorMessage(from: data)
                throw APIError.httpError(statusCode: http.statusCode, message: msg)
            }
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                print("Decode error for \(T.self): \(error)")
                print("Raw JSON: \(String(data: data, encoding: .utf8) ?? "nil")")
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    private func executeVoid(_ request: URLRequest) async throws {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
            if http.statusCode == 401 { throw APIError.unauthorized }
            guard (200..<300).contains(http.statusCode) else {
                let msg = extractErrorMessage(from: data)
                throw APIError.httpError(statusCode: http.statusCode, message: msg)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    private func executeSupabase<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
            guard (200..<300).contains(http.statusCode) else {
                let msg = extractErrorMessage(from: data)
                throw APIError.httpError(statusCode: http.statusCode, message: msg)
            }
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                print("Supabase decode error for \(T.self): \(error)")
                print("Raw JSON: \(String(data: data, encoding: .utf8) ?? "nil")")
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    private func extractErrorMessage(from data: Data) -> String? {
        if let dict = try? JSONDecoder().decode([String: String].self, from: data) {
            return dict["error_description"] ?? dict["error"] ?? dict["message"]
        }
        return nil
    }

    private func buildMultipartBody(images: [UIImage], boundary: String) -> Data {
        var body = Data()
        let prefix = "--\(boundary)\r\n"
        for (i, image) in images.enumerated() {
            guard let data = image.jpegData(compressionQuality: 0.8) else { continue }
            body.append(prefix.data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"images\"; filename=\"image\(i).jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(data)
            body.append("\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        return body
    }
}
