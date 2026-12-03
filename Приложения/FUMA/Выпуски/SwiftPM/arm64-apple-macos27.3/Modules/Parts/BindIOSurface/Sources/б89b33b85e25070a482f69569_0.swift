// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceRemoveAllValues

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б89b33b85e25070a482f69569_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceRemoveAllValues(IOSurfaceRef)", "Void", "IOSurfaceRemoveAllValues as @MainActor @Sendable (IOSurfaceRef) -> Void", IOSurfaceRemoveAllValues as @MainActor @Sendable (IOSurfaceRef) -> Void, зависимости: ["func IOSurface.IOSurfaceRemoveAllValues"], главныйАктор: true)
    }
}
#endif
