// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetSubsampling

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb1190b5d0b34219c39c41f4e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetSubsampling(IOSurfaceRef)", "IOSurfaceSubsampling", "IOSurfaceGetSubsampling as @MainActor @Sendable (IOSurfaceRef) -> IOSurfaceSubsampling", IOSurfaceGetSubsampling as @MainActor @Sendable (IOSurfaceRef) -> IOSurfaceSubsampling, зависимости: ["func IOSurface.IOSurfaceGetSubsampling"], главныйАктор: true)
    }
}
#endif
