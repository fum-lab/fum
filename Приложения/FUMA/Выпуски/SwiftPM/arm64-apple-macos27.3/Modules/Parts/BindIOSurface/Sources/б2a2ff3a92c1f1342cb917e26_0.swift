// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneBytesPerElement

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2a2ff3a92c1f1342cb917e26_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneBytesPerElement() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneBytesPerElement } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneBytesPerElement } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneBytesPerElement"], главныйАктор: true)
    }
}
#endif
