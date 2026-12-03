// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetBytesPerElement

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б193893306092b2e13282822b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetBytesPerElement(IOSurfaceRef)", "Int", "IOSurfaceGetBytesPerElement as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetBytesPerElement as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetBytesPerElement"], главныйАктор: true)
    }
}
#endif
