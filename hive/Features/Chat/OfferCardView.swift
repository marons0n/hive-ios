import SwiftUI

struct OfferCardView: View {
    let offerId: String
    let currentUserId: String
    @State private var offer: OfferDetail?
    @State private var isLoading = true
    @State private var error: String?

    var body: some View {
        Group {
            if isLoading {
                ProgressView().frame(maxWidth: .infinity)
            } else if let offer {
                OfferStatusCard(
                    offer: offer,
                    currentUserId: currentUserId,
                    onAccept:  { Task { await respond(action: "ACCEPT") } },
                    onDecline: { Task { await respond(action: "REJECT") } },
                    onComplete: { Task { await complete() } }
                )
            }
        }
        .task { await loadOffer() }
        .hiveToast($error)
    }

    private func loadOffer() async {
        isLoading = true
        defer { isLoading = false }
        do {
            offer = try await APIClient.shared.get(Endpoint.offer(offerId))
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func respond(action: String) async {
        do {
            let req = RespondOfferRequest(action: action)
            // Respond returns Offer (not OfferDetail), reload for full detail
            let _: Offer = try await APIClient.shared.patch(Endpoint.offer(offerId), body: req)
            await loadOffer()
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func complete() async {
        do {
            let _: Offer = try await APIClient.shared.post(Endpoint.completeOffer(offerId), body: EmptyResponse())
            await loadOffer()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
