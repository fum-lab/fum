// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceIncrementUseCount

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa908293ae416870a3b610cfd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceIncrementUseCount(IOSurfaceRef)", "Void", "IOSurfaceIncrementUseCount as @MainActor @Sendable (IOSurfaceRef) -> Void", IOSurfaceIncrementUseCount as @MainActor @Sendable (IOSurfaceRef) -> Void, зависимости: ["func IOSurface.IOSurfaceIncrementUseCount"], главныйАктор: true)
    }
}
#endif
