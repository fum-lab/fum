// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneBitsPerElement

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4a2a352f33f0c298ec0911dd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneBitsPerElement() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneBitsPerElement } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneBitsPerElement } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneBitsPerElement"], главныйАктор: true)
    }
}
#endif
