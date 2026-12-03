// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePixelSizeCastingAllowed

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б258bd7c0404f4252bd41bbaa_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePixelSizeCastingAllowed() get", "CoreFoundation.CFString", "{ kIOSurfacePixelSizeCastingAllowed } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePixelSizeCastingAllowed } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePixelSizeCastingAllowed"], главныйАктор: true)
    }
}
#endif
