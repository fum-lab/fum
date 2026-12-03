// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceCreate

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc71ad177966b1cb803a5f17a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceCreate(CoreFoundation.CFDictionary)", "IOSurfaceRef?", "IOSurfaceCreate as @MainActor @Sendable (CoreFoundation.CFDictionary) -> IOSurfaceRef?", IOSurfaceCreate as @MainActor @Sendable (CoreFoundation.CFDictionary) -> IOSurfaceRef?, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceCreate"], главныйАктор: true)
    }
}
#endif
