// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_RealityCoreTextureProcessing_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.!=(TextureSamplingQuality,TextureSamplingQuality)", "Bool", "{ $0 != $1 } as @Sendable (TextureSamplingQuality, TextureSamplingQuality) -> Bool", { $0 != $1 } as @Sendable (TextureSamplingQuality, TextureSamplingQuality) -> Bool, импорт: "RealityKit")
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.==(TextureSamplingQuality,TextureSamplingQuality)", "Bool", "{ $0 == $1 } as @Sendable (TextureSamplingQuality, TextureSamplingQuality) -> Bool", { $0 == $1 } as @Sendable (TextureSamplingQuality, TextureSamplingQuality) -> Bool, импорт: "RealityKit")
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.hashValue(TextureSamplingQuality)", "Int", "{ $0.hashValue } as @Sendable (TextureSamplingQuality) -> Int", { $0.hashValue } as @Sendable (TextureSamplingQuality) -> Int, импорт: "RealityKit")
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.high()", "TextureSamplingQuality", "{ TextureSamplingQuality.high } as @Sendable () -> TextureSamplingQuality", { TextureSamplingQuality.high } as @Sendable () -> TextureSamplingQuality, импорт: "RealityKit")
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.low()", "TextureSamplingQuality", "{ TextureSamplingQuality.low } as @Sendable () -> TextureSamplingQuality", { TextureSamplingQuality.low } as @Sendable () -> TextureSamplingQuality, импорт: "RealityKit")
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.normal()", "TextureSamplingQuality", "{ TextureSamplingQuality.normal } as @Sendable () -> TextureSamplingQuality", { TextureSamplingQuality.normal } as @Sendable () -> TextureSamplingQuality, импорт: "RealityKit")
        добавить("RealityCoreTextureProcessing.TextureSamplingQuality.veryHigh()", "TextureSamplingQuality", "{ TextureSamplingQuality.veryHigh } as @Sendable () -> TextureSamplingQuality", { TextureSamplingQuality.veryHigh } as @Sendable () -> TextureSamplingQuality, импорт: "RealityKit")
    }
}
#endif
