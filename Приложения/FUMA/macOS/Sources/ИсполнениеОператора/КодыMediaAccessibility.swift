// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import MediaAccessibility

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMediaAccessibility() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MediaAccessibility.MACaptionAppearanceBehavior.rawValue(MACaptionAppearanceBehavior)", "Int", "{ $0.rawValue } as @Sendable (MACaptionAppearanceBehavior) -> Int", { $0.rawValue } as @Sendable (MACaptionAppearanceBehavior) -> Int)
        добавить("MediaAccessibility.MACaptionAppearanceDisplayType.rawValue(MACaptionAppearanceDisplayType)", "Int", "{ $0.rawValue } as @Sendable (MACaptionAppearanceDisplayType) -> Int", { $0.rawValue } as @Sendable (MACaptionAppearanceDisplayType) -> Int)
        добавить("MediaAccessibility.MACaptionAppearanceDomain.rawValue(MACaptionAppearanceDomain)", "Int", "{ $0.rawValue } as @Sendable (MACaptionAppearanceDomain) -> Int", { $0.rawValue } as @Sendable (MACaptionAppearanceDomain) -> Int)
        добавить("MediaAccessibility.MACaptionAppearanceFontStyle.rawValue(MACaptionAppearanceFontStyle)", "Int", "{ $0.rawValue } as @Sendable (MACaptionAppearanceFontStyle) -> Int", { $0.rawValue } as @Sendable (MACaptionAppearanceFontStyle) -> Int)
        добавить("MediaAccessibility.MACaptionAppearanceTextEdgeStyle.rawValue(MACaptionAppearanceTextEdgeStyle)", "Int", "{ $0.rawValue } as @Sendable (MACaptionAppearanceTextEdgeStyle) -> Int", { $0.rawValue } as @Sendable (MACaptionAppearanceTextEdgeStyle) -> Int)
        добавить("MediaAccessibility.MAFlashingLightsProcessor.OptionKey.rawValue(MAFlashingLightsProcessor.OptionKey)", "String", "{ $0.rawValue } as @Sendable (MAFlashingLightsProcessor.OptionKey) -> String", { $0.rawValue } as @Sendable (MAFlashingLightsProcessor.OptionKey) -> String)
    }
}
#endif
