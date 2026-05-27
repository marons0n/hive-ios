import SwiftUI

struct EditListingView: View {
    let listingId: String
    @State private var vm = ListingDetailViewModel()
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var descriptionText = ""
    @State private var priceText = ""
    @State private var isLoading = false
    @State private var error: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.md) {
                if vm.isLoading {
                    ProgressView()
                } else {
                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("Title").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                        HiveTextField(placeholder: "Title", text: $title)
                    }

                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("Description").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                        TextEditor(text: $descriptionText)
                            .font(.hiveBody)
                            .frame(minHeight: 100)
                            .padding(HiveSpacing.sm)
                            .background(Color.hiveSurface)
                            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
                            .overlay(RoundedRectangle(cornerRadius: HiveRadius.md).stroke(Color.hiveBorder))
                    }

                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("Price (USD)").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                        HiveTextField(placeholder: "Price", text: $priceText, keyboardType: .decimalPad)
                    }

                    Button(isLoading ? "Saving..." : "Save Changes") {
                        Task { await save() }
                    }
                    .buttonStyle(HivePrimaryButtonStyle(isEnabled: !isLoading))
                    .disabled(isLoading)
                }
            }
            .padding(HiveSpacing.md)
        }
        .navigationTitle("Edit Listing")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.hiveBackground)
        .scrollDismissesKeyboard(.interactively)
        .hiveToast($error)
        .task {
            await vm.load(listingId: listingId)
            if let listing = vm.listing {
                title = listing.title
                descriptionText = listing.description ?? ""
                priceText = listing.price.map { String($0) } ?? ""
            }
        }
    }

    private func save() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let req = UpdateListingRequest(
                title: title.trimmed.isEmpty ? nil : title.trimmed,
                description: descriptionText.trimmed.isEmpty ? nil : descriptionText.trimmed,
                price: Double(priceText)
            )
            let _: ListingDetail = try await APIClient.shared.put(Endpoint.listing(listingId), body: req)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
