// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetElementHeightOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfd2ae55b968552bd85d37b31_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetElementHeightOfPlane(IOSurfaceRef,Int)", "Int", "IOSurfaceGetElementHeightOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int", IOSurfaceGetElementHeightOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetElementHeightOfPlane"], главныйАктор: true)
    }
}
#endif
