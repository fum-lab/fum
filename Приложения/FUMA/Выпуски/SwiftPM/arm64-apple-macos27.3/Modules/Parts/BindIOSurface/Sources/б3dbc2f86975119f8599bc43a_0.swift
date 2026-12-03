// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceCopybackInnerCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3dbc2f86975119f8599bc43a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceCopybackInnerCache() get", "Int", "{ kIOSurfaceCopybackInnerCache } as @Sendable () -> Int", { kIOSurfaceCopybackInnerCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceCopybackInnerCache"])
    }
}
#endif
