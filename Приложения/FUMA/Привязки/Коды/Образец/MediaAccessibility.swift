// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation
import MediaAccessibility

@MainActor func примерMediaAccessibility(_ значения: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    значения["MediaAccessibility.MACaptionAppearanceBehavior.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceBehavior.useContentIfAvailable.rawValue as Int)
    значения["MediaAccessibility.MACaptionAppearanceDisplayType.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceDisplayType.alwaysOn.rawValue as Int)
    значения["MediaAccessibility.MACaptionAppearanceDomain.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceDomain.user.rawValue as Int)
    значения["MediaAccessibility.MACaptionAppearanceFontStyle.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceFontStyle.casual.rawValue as Int)
    значения["MediaAccessibility.MACaptionAppearanceTextEdgeStyle.init(rawValue:CoreFoundation.CFIndex)"] = String(MACaptionAppearanceTextEdgeStyle.depressed.rawValue as Int)
    значения["MediaAccessibility.MAFlashingLightsProcessor.OptionKey.init(rawValue:String)"] = подобрать { (n: String) -> String? in MAFlashingLightsProcessor.OptionKey(rawValue: n).rawValue }
}
