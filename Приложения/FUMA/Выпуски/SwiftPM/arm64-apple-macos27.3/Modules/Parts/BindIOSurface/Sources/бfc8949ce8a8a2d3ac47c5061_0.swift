// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceElementWidth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfc8949ce8a8a2d3ac47c5061_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceElementWidth() get", "CoreFoundation.CFString", "{ kIOSurfaceElementWidth } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceElementWidth } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceElementWidth"], главныйАктор: true)
    }
}
#endif
