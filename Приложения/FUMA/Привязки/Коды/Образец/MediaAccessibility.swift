// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation
import MediaAccessibility

@MainActor func примерMediaAccessibility(_ числа: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    числа["MediaAccessibility.MACaptionAppearanceBehavior.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceBehavior.useContentIfAvailable.rawValue as Int)
    числа["MediaAccessibility.MACaptionAppearanceDisplayType.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceDisplayType.alwaysOn.rawValue as Int)
    числа["MediaAccessibility.MACaptionAppearanceDomain.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceDomain.user.rawValue as Int)
    числа["MediaAccessibility.MACaptionAppearanceFontStyle.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceFontStyle.casual.rawValue as Int)
    числа["MediaAccessibility.MACaptionAppearanceTextEdgeStyle.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceTextEdgeStyle.depressed.rawValue as Int)
}
