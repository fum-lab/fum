// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneComponentBitOffsets

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8587a9b77a00ba3ece283e75_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneComponentBitOffsets() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneComponentBitOffsets } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneComponentBitOffsets } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneComponentBitOffsets"], главныйАктор: true)
    }
}
#endif
