// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceAllocSize

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б80f37ca01ec458fb3804b1b0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceAllocSize() get", "CoreFoundation.CFString", "{ kIOSurfaceAllocSize } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceAllocSize } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceAllocSize"], главныйАктор: true)
    }
}
#endif
