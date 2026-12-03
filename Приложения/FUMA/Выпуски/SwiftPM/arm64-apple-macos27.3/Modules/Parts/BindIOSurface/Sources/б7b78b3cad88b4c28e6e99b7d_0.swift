// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetHeightOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7b78b3cad88b4c28e6e99b7d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetHeightOfPlane(IOSurfaceRef,Int)", "Int", "IOSurfaceGetHeightOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int", IOSurfaceGetHeightOfPlane as @MainActor @Sendable (IOSurfaceRef, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetHeightOfPlane"], главныйАктор: true)
    }
}
#endif
