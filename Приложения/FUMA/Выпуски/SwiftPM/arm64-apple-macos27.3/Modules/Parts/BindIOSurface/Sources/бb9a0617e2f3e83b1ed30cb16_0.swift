// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceSetValues

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb9a0617e2f3e83b1ed30cb16_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceSetValues(IOSurfaceRef,CoreFoundation.CFDictionary)", "Void", "IOSurfaceSetValues as @MainActor @Sendable (IOSurfaceRef, CoreFoundation.CFDictionary) -> Void", IOSurfaceSetValues as @MainActor @Sendable (IOSurfaceRef, CoreFoundation.CFDictionary) -> Void, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceSetValues"], главныйАктор: true)
    }
}
#endif
