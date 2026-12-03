// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceAllowsPixelSizeCasting

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1d869b13fc338f9d635926a0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceAllowsPixelSizeCasting(IOSurfaceRef)", "Bool", "IOSurfaceAllowsPixelSizeCasting as @MainActor @Sendable (IOSurfaceRef) -> Bool", IOSurfaceAllowsPixelSizeCasting as @MainActor @Sendable (IOSurfaceRef) -> Bool, зависимости: ["func IOSurface.IOSurfaceAllowsPixelSizeCasting"], главныйАктор: true)
    }
}
#endif
