// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceRemoveValue

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0a2a1839be038115f6e5c527_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceRemoveValue(IOSurfaceRef,CoreFoundation.CFString)", "Void", "IOSurfaceRemoveValue as @MainActor @Sendable (IOSurfaceRef, CoreFoundation.CFString) -> Void", IOSurfaceRemoveValue as @MainActor @Sendable (IOSurfaceRef, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceRemoveValue"], главныйАктор: true)
    }
}
#endif
