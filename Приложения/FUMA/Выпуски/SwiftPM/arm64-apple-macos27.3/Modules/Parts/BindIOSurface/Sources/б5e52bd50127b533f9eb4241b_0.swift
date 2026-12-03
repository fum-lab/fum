// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceMapCacheShift

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5e52bd50127b533f9eb4241b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceMapCacheShift() get", "Int", "{ kIOSurfaceMapCacheShift } as @Sendable () -> Int", { kIOSurfaceMapCacheShift } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceMapCacheShift"])
    }
}
#endif
