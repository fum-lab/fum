// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceCopyAllValues

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9a7c70ae760f540adb9f468a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceCopyAllValues(IOSurfaceRef)", "CoreFoundation.CFDictionary?", "IOSurfaceCopyAllValues as @MainActor @Sendable (IOSurfaceRef) -> CoreFoundation.CFDictionary?", IOSurfaceCopyAllValues as @MainActor @Sendable (IOSurfaceRef) -> CoreFoundation.CFDictionary?, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceCopyAllValues"], главныйАктор: true)
    }
}
#endif
