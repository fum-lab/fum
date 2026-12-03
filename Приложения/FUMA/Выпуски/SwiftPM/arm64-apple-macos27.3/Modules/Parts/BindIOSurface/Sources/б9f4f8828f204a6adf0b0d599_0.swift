// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceWriteThruCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9f4f8828f204a6adf0b0d599_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceWriteThruCache() get", "Int", "{ kIOSurfaceWriteThruCache } as @Sendable () -> Int", { kIOSurfaceWriteThruCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceWriteThruCache"])
    }
}
#endif
