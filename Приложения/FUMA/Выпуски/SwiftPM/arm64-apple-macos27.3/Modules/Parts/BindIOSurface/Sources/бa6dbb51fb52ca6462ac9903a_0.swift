// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetNumberOfComponentsOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa6dbb51fb52ca6462ac9903a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetNumberOfComponentsOfPlane(IOSurfaceRef,Int)", "Int", "IOSurfaceGetNumberOfComponentsOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int", IOSurfaceGetNumberOfComponentsOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetNumberOfComponentsOfPlane"], главныйАктор: true)
    }
}
#endif
