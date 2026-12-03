// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceLookup

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa0698d7d98d63e28f39aa4b0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceLookup(IOSurfaceID)", "IOSurfaceRef?", "IOSurfaceLookup as @MainActor @Sendable (IOSurfaceID) -> IOSurfaceRef?", IOSurfaceLookup as @MainActor @Sendable (IOSurfaceID) -> IOSurfaceRef?, зависимости: ["func IOSurface.IOSurfaceLookup"], главныйАктор: true)
    }
}
#endif
