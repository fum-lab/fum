// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetRangeOfComponentOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б821df16f233425495d0b2457_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetRangeOfComponentOfPlane(IOSurfaceRef,Int,Int)", "IOSurfaceComponentRange", "IOSurfaceGetRangeOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> IOSurfaceComponentRange", IOSurfaceGetRangeOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> IOSurfaceComponentRange, зависимости: ["func IOSurface.IOSurfaceGetRangeOfComponentOfPlane"], главныйАктор: true)
    }
}
#endif
