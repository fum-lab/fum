// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceMapWriteThruCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb73df3f9b01692060ceea4e4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceMapWriteThruCache() get", "Int", "{ kIOSurfaceMapWriteThruCache } as @Sendable () -> Int", { kIOSurfaceMapWriteThruCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceMapWriteThruCache"])
    }
}
#endif
