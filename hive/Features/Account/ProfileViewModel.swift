import Foundation
import Observation
import PhotosUI
import SwiftUI

@Observable
final class ProfileViewModel {
    var user: PublicUser?
    var listings: [ListingPreview] = []
    var isLoading = false
    var isEditing = false
    var error: String?
    var showImagePicker = false
    var avatarPickerItem: PhotosPickerItem?
    var draftBio = ""
    var isUploadingAvatar = false

    private let api = APIClient.shared

    func load(userId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let userReq: PublicUser = api.get(Endpoint.user(userId))
            async let listingsReq: ListingPage = api.get(Endpoint.userListings(userId))
            user = try await userReq
            listings = (try? await listingsReq)?.content ?? []
            draftBio = user?.bio ?? ""
        } catch {
            self.error = error.localizedDescription
        }
    }

    func saveProfile(userId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            var req = UpdateUserRequest()
            req.bio = draftBio
            let _: UserEnvelope = try await api.patch(Endpoint.me, body: req)
            // Reload public profile
            user = try await api.get(Endpoint.user(userId))
            isEditing = false
        } catch {
            self.error = error.localizedDescription
        }
    }
}
