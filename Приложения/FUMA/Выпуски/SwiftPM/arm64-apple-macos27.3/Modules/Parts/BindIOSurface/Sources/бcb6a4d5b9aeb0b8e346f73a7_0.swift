// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetElementHeight

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcb6a4d5b9aeb0b8e346f73a7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetElementHeight(IOSurfaceRef)", "Int", "IOSurfaceGetElementHeight as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetElementHeight as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetElementHeight"], главныйАктор: true)
    }
}
#endif
