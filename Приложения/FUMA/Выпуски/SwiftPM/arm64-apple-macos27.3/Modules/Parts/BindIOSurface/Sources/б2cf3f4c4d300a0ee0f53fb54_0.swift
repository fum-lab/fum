// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetSeed

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2cf3f4c4d300a0ee0f53fb54_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetSeed(IOSurfaceRef)", "UInt32", "IOSurfaceGetSeed as @MainActor @Sendable (IOSurfaceRef) -> UInt32", IOSurfaceGetSeed as @MainActor @Sendable (IOSurfaceRef) -> UInt32, зависимости: ["func IOSurface.IOSurfaceGetSeed"], главныйАктор: true)
    }
}
#endif
