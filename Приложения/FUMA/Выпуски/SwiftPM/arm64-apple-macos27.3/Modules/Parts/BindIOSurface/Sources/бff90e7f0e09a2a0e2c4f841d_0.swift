// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePixelFormat

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бff90e7f0e09a2a0e2c4f841d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePixelFormat() get", "CoreFoundation.CFString", "{ kIOSurfacePixelFormat } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePixelFormat } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePixelFormat"], главныйАктор: true)
    }
}
#endif
