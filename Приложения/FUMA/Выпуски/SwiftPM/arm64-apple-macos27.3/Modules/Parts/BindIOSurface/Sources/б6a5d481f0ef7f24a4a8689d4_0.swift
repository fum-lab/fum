// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceMapWriteCombineCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6a5d481f0ef7f24a4a8689d4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceMapWriteCombineCache() get", "Int", "{ kIOSurfaceMapWriteCombineCache } as @Sendable () -> Int", { kIOSurfaceMapWriteCombineCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceMapWriteCombineCache"])
    }
}
#endif
