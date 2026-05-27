import Foundation

enum HiveSpacing {
    static let xs: CGFloat  = 4
    static let sm: CGFloat  = 8
    static let md: CGFloat  = 16
    static let lg: CGFloat  = 24
    static let xl: CGFloat  = 32
    static let xxl: CGFloat = 48
}

enum HiveRadius {
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 20
    static let pill: CGFloat = 999
}

import SwiftUI

enum HiveShadow {
    static func card(_ view: some View) -> some View {
        view.shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}
