import SwiftUI

extension Font {
    // Using system font (SF Pro) as default.
    // To use Satoshi: add .ttf files to the project, register in Info.plist under UIAppFonts,
    // then replace Font.system(...) with Font.custom("Satoshi-Bold", size: 32), etc.
    static let hiveH1      = Font.system(size: 32, weight: .bold)
    static let hiveH2      = Font.system(size: 24, weight: .semibold)
    static let hiveH3      = Font.system(size: 20, weight: .semibold)
    static let hiveBody    = Font.system(size: 16, weight: .regular)
    static let hiveBodySemibold = Font.system(size: 16, weight: .semibold)
    static let hiveCaption = Font.system(size: 12, weight: .regular)
    static let hiveCaptionSemibold = Font.system(size: 12, weight: .semibold)
    static let hiveSmall   = Font.system(size: 14, weight: .regular)
}
