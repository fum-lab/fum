// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceElementHeight

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б93d3c77f3c7754909bb42aad_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceElementHeight() get", "CoreFoundation.CFString", "{ kIOSurfaceElementHeight } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceElementHeight } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceElementHeight"], главныйАктор: true)
    }
}
#endif
