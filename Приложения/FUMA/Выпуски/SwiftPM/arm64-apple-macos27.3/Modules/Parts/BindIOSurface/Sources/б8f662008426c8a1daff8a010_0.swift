// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceMapCopybackInnerCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8f662008426c8a1daff8a010_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceMapCopybackInnerCache() get", "Int", "{ kIOSurfaceMapCopybackInnerCache } as @Sendable () -> Int", { kIOSurfaceMapCopybackInnerCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceMapCopybackInnerCache"])
    }
}
#endif
