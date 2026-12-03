// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetBytesPerRowOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бaa579843da98f4fbf1858b09_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef,Int)", "Int", "IOSurfaceGetBytesPerRowOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int", IOSurfaceGetBytesPerRowOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetBytesPerRowOfPlane"], главныйАктор: true)
    }
}
#endif
