// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneComponentNames

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb3caba16a4bb9d64cfac17e6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneComponentNames() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneComponentNames } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneComponentNames } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneComponentNames"], главныйАктор: true)
    }
}
#endif
