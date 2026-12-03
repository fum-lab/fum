// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceContentHeadroom

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б07719e7cf9b86ed17dd7a3bd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceContentHeadroom() get", "CoreFoundation.CFString", "{ kIOSurfaceContentHeadroom } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceContentHeadroom } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceContentHeadroom"], главныйАктор: true)
    }
}
#endif
