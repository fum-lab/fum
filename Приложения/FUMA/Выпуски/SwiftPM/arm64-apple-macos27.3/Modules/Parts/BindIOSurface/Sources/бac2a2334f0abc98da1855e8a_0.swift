// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceBytesPerElement

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бac2a2334f0abc98da1855e8a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceBytesPerElement() get", "CoreFoundation.CFString", "{ kIOSurfaceBytesPerElement } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceBytesPerElement } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceBytesPerElement"], главныйАктор: true)
    }
}
#endif
