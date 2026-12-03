// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceName

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3c89924a0fa8d141e8b1cadc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceName() get", "CoreFoundation.CFString", "{ kIOSurfaceName } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceName } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceName"], главныйАктор: true)
    }
}
#endif
