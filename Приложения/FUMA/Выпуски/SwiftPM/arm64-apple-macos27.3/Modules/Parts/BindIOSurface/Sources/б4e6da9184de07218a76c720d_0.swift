// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceHeight

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4e6da9184de07218a76c720d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceHeight() get", "CoreFoundation.CFString", "{ kIOSurfaceHeight } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceHeight } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceHeight"], главныйАктор: true)
    }
}
#endif
