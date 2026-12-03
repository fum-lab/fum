// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceMapInhibitCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0e24bd43d3162b8b2f20e21e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceMapInhibitCache() get", "Int", "{ kIOSurfaceMapInhibitCache } as @Sendable () -> Int", { kIOSurfaceMapInhibitCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceMapInhibitCache"])
    }
}
#endif
