// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceInhibitCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe67ab3e926c219689c6efe82_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceInhibitCache() get", "Int", "{ kIOSurfaceInhibitCache } as @Sendable () -> Int", { kIOSurfaceInhibitCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceInhibitCache"])
    }
}
#endif
