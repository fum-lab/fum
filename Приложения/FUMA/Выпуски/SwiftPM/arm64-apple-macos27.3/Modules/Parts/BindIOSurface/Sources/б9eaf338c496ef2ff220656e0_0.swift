// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneInfo

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9eaf338c496ef2ff220656e0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneInfo() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneInfo } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneInfo } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneInfo"], главныйАктор: true)
    }
}
#endif
