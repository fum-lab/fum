// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneBase

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б617aa4cf0db19ae1b4b46c95_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneBase() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneBase } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneBase } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneBase"], главныйАктор: true)
    }
}
#endif
