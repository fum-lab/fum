// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Accessibility
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAccessibility() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Accessibility.AXChartDescriptor.ContentDirection.rawValue(AXChartDescriptor.ContentDirection)", "Int", "{ $0.rawValue } as @Sendable (AXChartDescriptor.ContentDirection) -> Int", { $0.rawValue } as @Sendable (AXChartDescriptor.ContentDirection) -> Int)
        добавить("Accessibility.AXCustomContent.Importance.rawValue(AXCustomContent.Importance)", "UInt", "{ $0.rawValue } as @Sendable (AXCustomContent.Importance) -> UInt", { $0.rawValue } as @Sendable (AXCustomContent.Importance) -> UInt)
        добавить("Accessibility.AXNumericDataAxisDescriptor.ScaleType.rawValue(AXNumericDataAxisDescriptor.ScaleType)", "Int", "{ $0.rawValue } as @Sendable (AXNumericDataAxisDescriptor.ScaleType) -> Int", { $0.rawValue } as @Sendable (AXNumericDataAxisDescriptor.ScaleType) -> Int)
        добавить("Accessibility.AccessibilitySettings.Feature.rawValue(AccessibilitySettings.Feature)", "Int", "{ $0.rawValue } as @Sendable (AccessibilitySettings.Feature) -> Int", { $0.rawValue } as @Sendable (AccessibilitySettings.Feature) -> Int)
        добавить("Accessibility.AccessibilityTechnology.rawValue(AccessibilityTechnology)", "String", "{ $0.rawValue } as @Sendable (AccessibilityTechnology) -> String", { $0.rawValue } as @Sendable (AccessibilityTechnology) -> String)
    }
}
#endif
