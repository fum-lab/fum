// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetTypeID

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б02d9ba22d82a0d4b722fa2d0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetTypeID()", "CoreFoundation.CFTypeID", "IOSurfaceGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", IOSurfaceGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceGetTypeID"])
    }
}
#endif
