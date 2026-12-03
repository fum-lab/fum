// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceColorSpace

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0f8ce80bece6564856d2a6a0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceColorSpace() get", "CoreFoundation.CFString", "{ kIOSurfaceColorSpace } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceColorSpace } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceColorSpace"], главныйАктор: true)
    }
}
#endif
