import SwiftUI

extension Color {
    static let hiveBackground  = Color(hex: "#fffdf5")
    static let hiveAccent      = Color(hex: "#EEAC11")
    static let hiveSurface     = Color.white
    static let hiveTextPrimary = Color.black
    static let hiveTextMuted   = Color(hex: "#687076")
    static let hiveBorder      = Color(hex: "#e0e0e0")
    static let hiveError       = Color(hex: "#E53935")

    init(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >>  8) & 0xFF) / 255.0
        let b = Double( rgb        & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
