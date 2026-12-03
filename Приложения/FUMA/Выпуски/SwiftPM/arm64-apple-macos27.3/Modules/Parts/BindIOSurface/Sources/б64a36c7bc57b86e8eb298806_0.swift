// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetWidthOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б64a36c7bc57b86e8eb298806_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetWidthOfPlane(IOSurfaceRef,Int)", "Int", "IOSurfaceGetWidthOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int", IOSurfaceGetWidthOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetWidthOfPlane"], главныйАктор: true)
    }
}
#endif
