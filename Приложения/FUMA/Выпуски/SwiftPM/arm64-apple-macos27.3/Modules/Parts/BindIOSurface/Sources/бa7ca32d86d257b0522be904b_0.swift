// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceCacheMode

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa7ca32d86d257b0522be904b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceCacheMode() get", "CoreFoundation.CFString", "{ kIOSurfaceCacheMode } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceCacheMode } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceCacheMode"], главныйАктор: true)
    }
}
#endif
