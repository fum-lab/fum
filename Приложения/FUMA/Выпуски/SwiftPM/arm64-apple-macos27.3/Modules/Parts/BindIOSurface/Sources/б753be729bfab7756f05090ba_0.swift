// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetElementWidth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б753be729bfab7756f05090ba_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetElementWidth(IOSurfaceRef)", "Int", "IOSurfaceGetElementWidth as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetElementWidth as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetElementWidth"], главныйАктор: true)
    }
}
#endif
