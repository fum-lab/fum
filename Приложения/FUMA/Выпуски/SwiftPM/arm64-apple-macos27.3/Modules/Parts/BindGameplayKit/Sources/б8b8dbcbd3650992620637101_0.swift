// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import GameplayKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8b8dbcbd3650992620637101_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameplayKit.GKNoise.gradientColors(GKNoise)", "[Foundation.NSNumber : AppKit.NSColor]", "{ $0.gradientColors } as @MainActor @Sendable (GKNoise) -> [Foundation.NSNumber : AppKit.NSColor]", { $0.gradientColors } as @MainActor @Sendable (GKNoise) -> [Foundation.NSNumber : AppKit.NSColor], зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("GameplayKit.GKNoise.gradientColors(GKNoise,[Foundation.NSNumber : AppKit.NSColor]) set", "Void", "{ $0.gradientColors = $1 } as @MainActor @Sendable (inout GKNoise, [Foundation.NSNumber : AppKit.NSColor]) -> Void", { $0.gradientColors = $1 } as @MainActor @Sendable (inout GKNoise, [Foundation.NSNumber : AppKit.NSColor]) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GameplayKit.GKNoise.init(GKNoiseSource,gradientColors:[Foundation.NSNumber : AppKit.NSColor])", "GKNoise", "{ GKNoise($0, gradientColors: $1) } as @MainActor @Sendable (GKNoiseSource, [Foundation.NSNumber : AppKit.NSColor]) -> GKNoise", { GKNoise($0, gradientColors: $1) } as @MainActor @Sendable (GKNoiseSource, [Foundation.NSNumber : AppKit.NSColor]) -> GKNoise, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
