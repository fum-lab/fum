// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceOffset

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfb61c4520d68a3e489a13539_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceOffset() get", "CoreFoundation.CFString", "{ kIOSurfaceOffset } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceOffset } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceOffset"], главныйАктор: true)
    }
}
#endif
