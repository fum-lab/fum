// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceDefaultCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б727622775e7aab479ae078a3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceDefaultCache() get", "Int", "{ kIOSurfaceDefaultCache } as @Sendable () -> Int", { kIOSurfaceDefaultCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceDefaultCache"])
    }
}
#endif
