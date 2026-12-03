// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceCopybackCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbdbda816aa2a535e663735fe_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceCopybackCache() get", "Int", "{ kIOSurfaceCopybackCache } as @Sendable () -> Int", { kIOSurfaceCopybackCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceCopybackCache"])
    }
}
#endif
