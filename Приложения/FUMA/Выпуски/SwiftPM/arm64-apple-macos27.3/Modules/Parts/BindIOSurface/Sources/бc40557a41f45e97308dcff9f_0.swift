// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceMapCopybackCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc40557a41f45e97308dcff9f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceMapCopybackCache() get", "Int", "{ kIOSurfaceMapCopybackCache } as @Sendable () -> Int", { kIOSurfaceMapCopybackCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceMapCopybackCache"])
    }
}
#endif
