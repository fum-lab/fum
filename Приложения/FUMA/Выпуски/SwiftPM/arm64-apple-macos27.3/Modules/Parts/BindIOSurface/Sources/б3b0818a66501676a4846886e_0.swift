// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneBytesPerRow

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3b0818a66501676a4846886e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneBytesPerRow() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneBytesPerRow } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneBytesPerRow } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneBytesPerRow"], главныйАктор: true)
    }
}
#endif
