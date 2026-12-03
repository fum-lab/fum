// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetTypeOfComponentOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б461a544506c320cefa6704cf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetTypeOfComponentOfPlane(IOSurfaceRef,Int,Int)", "IOSurfaceComponentType", "IOSurfaceGetTypeOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> IOSurfaceComponentType", IOSurfaceGetTypeOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> IOSurfaceComponentType, зависимости: ["func IOSurface.IOSurfaceGetTypeOfComponentOfPlane"], главныйАктор: true)
    }
}
#endif
