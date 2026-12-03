// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetBytesPerElementOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe1834c035716ccf590983efb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetBytesPerElementOfPlane(IOSurfaceRef,Int)", "Int", "IOSurfaceGetBytesPerElementOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int", IOSurfaceGetBytesPerElementOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetBytesPerElementOfPlane"], главныйАктор: true)
    }
}
#endif
