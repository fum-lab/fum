// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneComponentTypes

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б84920c903e20e4da2b42b8d2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneComponentTypes() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneComponentTypes } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneComponentTypes } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneComponentTypes"], главныйАктор: true)
    }
}
#endif
