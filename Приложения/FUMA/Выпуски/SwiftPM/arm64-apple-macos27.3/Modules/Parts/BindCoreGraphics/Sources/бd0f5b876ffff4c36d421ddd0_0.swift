// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import class ColorSync.ColorSyncProfile

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd0f5b876ffff4c36d421ddd0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.ColorSyncProfile.!=(ColorSyncProfile,ColorSyncProfile)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (ColorSyncProfile, ColorSyncProfile) -> Bool", { $0 != $1 } as @MainActor @Sendable (ColorSyncProfile, ColorSyncProfile) -> Bool, зависимости: ["class ColorSync.ColorSyncProfile"], главныйАктор: true)
        добавить("CoreGraphics.ColorSyncProfile.==(ColorSyncProfile,ColorSyncProfile)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (ColorSyncProfile, ColorSyncProfile) -> Bool", { $0 == $1 } as @MainActor @Sendable (ColorSyncProfile, ColorSyncProfile) -> Bool, зависимости: ["class ColorSync.ColorSyncProfile"], главныйАктор: true)
        добавить("CoreGraphics.ColorSyncProfile.hashValue(ColorSyncProfile)", "Int", "{ $0.hashValue } as @MainActor @Sendable (ColorSyncProfile) -> Int", { $0.hashValue } as @MainActor @Sendable (ColorSyncProfile) -> Int, зависимости: ["class ColorSync.ColorSyncProfile"], главныйАктор: true)
    }
}
#endif
