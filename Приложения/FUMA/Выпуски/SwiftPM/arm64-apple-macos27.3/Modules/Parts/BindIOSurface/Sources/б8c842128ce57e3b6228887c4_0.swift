// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetNameOfComponentOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8c842128ce57e3b6228887c4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetNameOfComponentOfPlane(IOSurfaceRef,Int,Int)", "IOSurfaceComponentName", "IOSurfaceGetNameOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> IOSurfaceComponentName", IOSurfaceGetNameOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> IOSurfaceComponentName, зависимости: ["func IOSurface.IOSurfaceGetNameOfComponentOfPlane"], главныйАктор: true)
    }
}
#endif
