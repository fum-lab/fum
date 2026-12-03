// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfacePlaneOffset

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б42126909ca636d985198b518_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfacePlaneOffset() get", "CoreFoundation.CFString", "{ kIOSurfacePlaneOffset } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfacePlaneOffset } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfacePlaneOffset"], главныйАктор: true)
    }
}
#endif
