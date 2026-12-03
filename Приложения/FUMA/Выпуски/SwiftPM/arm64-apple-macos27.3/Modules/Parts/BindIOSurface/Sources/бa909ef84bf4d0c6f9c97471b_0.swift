// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetWidth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa909ef84bf4d0c6f9c97471b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetWidth(IOSurfaceRef)", "Int", "IOSurfaceGetWidth as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetWidth as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetWidth"], главныйАктор: true)
    }
}
#endif
