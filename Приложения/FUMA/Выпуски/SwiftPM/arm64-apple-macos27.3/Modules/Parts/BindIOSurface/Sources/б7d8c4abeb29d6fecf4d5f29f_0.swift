// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetBitOffsetOfComponentOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7d8c4abeb29d6fecf4d5f29f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetBitOffsetOfComponentOfPlane(IOSurfaceRef,Int,Int)", "Int", "IOSurfaceGetBitOffsetOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> Int", IOSurfaceGetBitOffsetOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetBitOffsetOfComponentOfPlane"], главныйАктор: true)
    }
}
#endif
