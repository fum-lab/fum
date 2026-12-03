// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceBytesPerRow

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb6770ebfae384c946187a93f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceBytesPerRow() get", "CoreFoundation.CFString", "{ kIOSurfaceBytesPerRow } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceBytesPerRow } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceBytesPerRow"], главныйАктор: true)
    }
}
#endif
