import SwiftUI

// Reusable offer status card shown in listing detail / chat
struct OfferStatusCard: View {
    let offer: OfferDetail
    let currentUserId: String
    var onAccept: (() -> Void)? = nil
    var onDecline: (() -> Void)? = nil
    var onComplete: (() -> Void)? = nil

    private var isBuyer:  Bool { offer.buyerId == currentUserId }
    private var isSeller: Bool { offer.sellerId == currentUserId }
    private var statusUp: String { offer.status.uppercased() }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(offer.listing.title)
                        .font(.hiveBodySemibold)
                        .lineLimit(1)
                    if let price = offer.offeredPrice {
                        Text("Offer: \(price, format: .currency(code: "USD"))")
                            .font(.hiveSmall)
                            .foregroundStyle(Color.hiveTextMuted)
                    } else {
                        Text("Trade offer")
                            .font(.hiveSmall)
                            .foregroundStyle(Color.hiveTextMuted)
                    }
                }
                Spacer()
                offerStatusBadge
            }

            if statusUp == "PENDING" && isSeller {
                HStack(spacing: 8) {
                    Button("Decline") { onDecline?() }
                        .buttonStyle(HiveSecondaryButtonStyle())
                    Button("Accept") { onAccept?() }
                        .buttonStyle(HivePrimaryButtonStyle())
                }
            } else if statusUp == "ACCEPTED" && isBuyer {
                Button("Mark Complete") { onComplete?() }
                    .buttonStyle(HivePrimaryButtonStyle())
            }
        }
        .padding(HiveSpacing.md)
        .background(Color.hiveSurface)
        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
        .overlay(
            RoundedRectangle(cornerRadius: HiveRadius.md)
                .stroke(statusBorderColor, lineWidth: 1.5)
        )
    }

    @ViewBuilder
    private var offerStatusBadge: some View {
        Text(statusUp.capitalized)
            .font(.hiveCaptionSemibold)
            .foregroundStyle(statusTextColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(statusBgColor)
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
    }

    private var statusBorderColor: Color {
        switch statusUp {
        case "PENDING":   return Color.hiveAccent.opacity(0.4)
        case "ACCEPTED":  return .green.opacity(0.4)
        case "REJECTED":  return .red.opacity(0.4)
        case "COMPLETED": return Color.hiveBorder
        default:          return Color.hiveBorder
        }
    }

    private var statusBgColor: Color {
        switch statusUp {
        case "PENDING":   return Color.hiveAccent.opacity(0.15)
        case "ACCEPTED":  return .green.opacity(0.12)
        case "REJECTED":  return .red.opacity(0.12)
        case "COMPLETED": return Color.hiveBorder.opacity(0.4)
        default:          return Color.hiveBorder.opacity(0.4)
        }
    }

    private var statusTextColor: Color {
        switch statusUp {
        case "PENDING":   return .orange
        case "ACCEPTED":  return .green
        case "REJECTED":  return .red
        case "COMPLETED": return Color.hiveTextMuted
        default:          return Color.hiveTextMuted
        }
    }
}
