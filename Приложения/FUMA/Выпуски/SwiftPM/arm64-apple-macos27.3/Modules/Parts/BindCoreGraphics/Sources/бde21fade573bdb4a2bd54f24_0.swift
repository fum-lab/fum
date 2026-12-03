// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreGraphics
import Foundation
import class ColorSync.ColorSyncProfile

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бde21fade573bdb4a2bd54f24_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.CGColorSpaceCreateWithColorSyncProfile(ColorSyncProfile?,CoreFoundation.CFDictionary?)", "CGColorSpace?", "CoreGraphics.CGColorSpaceCreateWithColorSyncProfile as @MainActor @Sendable (ColorSyncProfile?, CoreFoundation.CFDictionary?) -> CGColorSpace?", CoreGraphics.CGColorSpaceCreateWithColorSyncProfile as @MainActor @Sendable (ColorSyncProfile?, CoreFoundation.CFDictionary?) -> CGColorSpace?, зависимости: ["CoreFoundation", "class ColorSync.ColorSyncProfile"], главныйАктор: true)
    }
}
#endif
