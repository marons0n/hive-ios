import SwiftUI

struct ImageCarouselView: View {
    let imageUrls: [String]
    @State private var currentIndex = 0

    var body: some View {
        TabView(selection: $currentIndex) {
            ForEach(imageUrls.indices, id: \.self) { i in
                CachedAsyncImage(url: URL(string: imageUrls[i]))
                    .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
    }
}
