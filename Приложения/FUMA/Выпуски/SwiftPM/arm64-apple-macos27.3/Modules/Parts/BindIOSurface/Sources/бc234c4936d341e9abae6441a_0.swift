// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceSuccess

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc234c4936d341e9abae6441a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceSuccess() get", "Int32", "{ kIOSurfaceSuccess } as @Sendable () -> Int32", { kIOSurfaceSuccess } as @Sendable () -> Int32, зависимости: ["var IOSurface.kIOSurfaceSuccess"])
    }
}
#endif
