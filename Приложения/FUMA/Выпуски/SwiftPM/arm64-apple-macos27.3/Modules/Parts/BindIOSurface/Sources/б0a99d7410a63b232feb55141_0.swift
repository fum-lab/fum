// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceICCProfile

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0a99d7410a63b232feb55141_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceICCProfile() get", "CoreFoundation.CFString", "{ kIOSurfaceICCProfile } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceICCProfile } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceICCProfile"], главныйАктор: true)
    }
}
#endif
