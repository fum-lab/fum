// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneWidth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4c4514c45745d7f1e6acd45a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneWidth() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneWidth } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneWidth } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneWidth"], главныйАктор: true)
    }
}
#endif
