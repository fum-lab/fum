// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceDecrementUseCount

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б59d4a7a5add1d66ba96e5d5c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceDecrementUseCount(IOSurfaceRef)", "Void", "IOSurfaceDecrementUseCount as @MainActor @Sendable (IOSurfaceRef) -> Void", IOSurfaceDecrementUseCount as @MainActor @Sendable (IOSurfaceRef) -> Void, зависимости: ["func IOSurface.IOSurfaceDecrementUseCount"], главныйАктор: true)
    }
}
#endif
