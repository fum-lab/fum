// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceIsInUse

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б125b69d53af7eb04cb2fdb87_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceIsInUse(IOSurfaceRef)", "Bool", "IOSurfaceIsInUse as @MainActor @Sendable (IOSurfaceRef) -> Bool", IOSurfaceIsInUse as @MainActor @Sendable (IOSurfaceRef) -> Bool, зависимости: ["func IOSurface.IOSurfaceIsInUse"], главныйАктор: true)
    }
}
#endif
