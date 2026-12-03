// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneComponentBitDepths

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5c07aa90f3036079113a5b31_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneComponentBitDepths() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneComponentBitDepths } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneComponentBitDepths } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneComponentBitDepths"], главныйАктор: true)
    }
}
#endif
