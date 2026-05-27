import Foundation
import UIKit
import Observation
import PhotosUI
import SwiftUI

@Observable
final class CreateListingViewModel {
    var step = 0
    var isLoading = false
    var error: String?
    var didPost = false

    // Step 1: Info
    var title = ""
    var descriptionText = ""
    var selectedCategoryIds: Set<Int> = []

    // Step 2: Type
    var listingType = "item"    // "item" or "service"
    var forSale = true
    var forTrade = false

    // Step 3: Price/Trade
    var priceText = ""
    var tradeCategoryIds: Set<Int> = []

    // Step 4: Photos
    var selectedImages: [UIImage] = []
    var pickerItems: [PhotosPickerItem] = []

    var condition = "good"      // default condition

    var canAdvance: Bool {
        switch step {
        case 0: return !title.trimmed.isEmpty && !selectedCategoryIds.isEmpty
        case 1: return forSale || forTrade
        case 2:
            if forSale { return !priceText.isEmpty && Double(priceText) != nil }
            return true
        case 3: return !selectedImages.isEmpty
        default: return false
        }
    }

    func back() { if step > 0 { step -= 1 } }

    func loadPhotos(from items: [PhotosPickerItem]) {
        Task {
            var loaded: [UIImage] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    loaded.append(img)
                }
            }
            selectedImages = loaded
        }
    }

    func removePhoto(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
    }

    func submit(categories: [AppCategory]) async {
        isLoading = true
        defer { isLoading = false }
        do {
            // 1. Create listing
            let price: Double? = forSale ? Double(priceText) : nil
            let req = CreateListingRequest(
                title: title.trimmed,
                description: descriptionText.trimmed,
                price: price,
                listingType: listingType,
                isTradeable: forTrade ? true : nil,
                categoryIds: Array(selectedCategoryIds),
                tradeCategoryIds: Array(tradeCategoryIds),
                condition: condition
            )
            let listing: ListingDetail = try await APIClient.shared.post(Endpoint.listings, body: req)

            // 2. Upload images
            if !selectedImages.isEmpty {
                let _: [String] = try await APIClient.shared.upload(Endpoint.listingImages(listing.id), images: selectedImages)
            }

            didPost = true
        } catch {
            self.error = error.localizedDescription
        }
    }
}
