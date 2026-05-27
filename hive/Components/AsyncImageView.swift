import SwiftUI

// MARK: - Image Cache
final class ImageCache {
    static let shared = ImageCache()
    private init() {}

    private let cache = NSCache<NSURL, UIImage>()

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    func store(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }

    func load(_ url: URL) async -> UIImage? {
        if let cached = image(for: url) { return cached }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let img = UIImage(data: data) {
                store(img, for: url)
                return img
            }
        } catch {}
        return nil
    }
}

// MARK: - Cached Async Image View
struct CachedAsyncImage: View {
    let url: URL?
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                Rectangle()
                    .fill(Color.hiveBorder.opacity(0.3))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundStyle(Color.hiveTextMuted)
                    )
            }
        }
        .task(id: url) {
            guard let url else { return }
            image = await ImageCache.shared.load(url)
        }
    }
}

// MARK: - Avatar Image
struct AvatarImage: View {
    let url: String?
    let size: CGFloat
    var placeholder: String = "person.circle.fill"

    var body: some View {
        Group {
            if let urlStr = url, let url = URL(string: urlStr) {
                CachedAsyncImage(url: url, contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                Image(systemName: placeholder)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color.hiveTextMuted)
                    .frame(width: size, height: size)
            }
        }
    }
}
