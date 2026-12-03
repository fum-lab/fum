// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneSize

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7c7533a8d3a8d9c24479b479_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneSize() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneSize } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneSize } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneSize"], главныйАктор: true)
    }
}
#endif
