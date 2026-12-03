// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetBitDepthOfComponentOfPlane

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3b70549f37e03ebc843e05c8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetBitDepthOfComponentOfPlane(IOSurfaceRef,Int,Int)", "Int", "IOSurfaceGetBitDepthOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> Int", IOSurfaceGetBitDepthOfComponentOfPlane as @MainActor @Sendable (IOSurfaceRef, Int, Int) -> Int, зависимости: ["func IOSurface.IOSurfaceGetBitDepthOfComponentOfPlane"], главныйАктор: true)
    }
}
#endif
