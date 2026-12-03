// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceWidth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa831c21b16931f41cae05544_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceWidth() get", "CoreFoundation.CFString", "{ kIOSurfaceWidth } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceWidth } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceWidth"], главныйАктор: true)
    }
}
#endif
