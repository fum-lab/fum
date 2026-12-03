// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneComponentRanges

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe3d4788ff4b4cb243b45e9da_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneComponentRanges() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneComponentRanges } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneComponentRanges } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneComponentRanges"], главныйАктор: true)
    }
}
#endif
