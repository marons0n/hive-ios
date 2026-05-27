import SwiftUI

struct ListingCard: View {
    let item: HomeForYouItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .bottomLeading) {
                CachedAsyncImage(url: URL(string: item.images.first?.thumbnailUrl ?? ""))
                    .frame(height: 160)
                    .clipped()

                if item.isTradeable {
                    Text("Trade")
                        .font(.hiveCaptionSemibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.hiveAccent.opacity(0.9))
                        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.sm))
                        .padding(8)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md, style: .continuous))

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.hiveSmall)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.hiveTextPrimary)
                    .lineLimit(2)

                if let price = item.price {
                    Text(price, format: .currency(code: "USD"))
                        .font(.hiveSmall)
                        .foregroundStyle(Color.hiveAccent)
                        .fontWeight(.semibold)
                } else {
                    Text("Trade only")
                        .font(.hiveCaption)
                        .foregroundStyle(Color.hiveTextMuted)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }
}

// Feed version from ListingFeedItem
struct ListingFeedCard: View {
    let item: ListingFeedItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CachedAsyncImage(url: URL(string: item.images.first?.thumbnailUrl ?? item.images.first?.imageUrl ?? ""))
                .frame(height: 160)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.hiveSmall)
                    .fontWeight(.semibold)
                    .lineLimit(2)

                if let price = item.price {
                    Text(price, format: .currency(code: "USD"))
                        .font(.hiveSmall)
                        .foregroundStyle(Color.hiveAccent)
                        .fontWeight(.semibold)
                } else {
                    Text("Trade only")
                        .font(.hiveCaption)
                        .foregroundStyle(Color.hiveTextMuted)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }
}
