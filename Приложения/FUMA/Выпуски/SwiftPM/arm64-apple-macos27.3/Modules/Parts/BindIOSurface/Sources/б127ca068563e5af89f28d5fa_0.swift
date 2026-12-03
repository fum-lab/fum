// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetPlaneCount

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б127ca068563e5af89f28d5fa_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetPlaneCount(IOSurfaceRef)", "Int", "IOSurfaceGetPlaneCount as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetPlaneCount as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetPlaneCount"], главныйАктор: true)
    }
}
#endif
