// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetUseCount

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б281379f425dd6fe1053f689b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetUseCount(IOSurfaceRef)", "Int32", "IOSurfaceGetUseCount as @MainActor @Sendable (IOSurfaceRef) -> Int32", IOSurfaceGetUseCount as @MainActor @Sendable (IOSurfaceRef) -> Int32, зависимости: ["func IOSurface.IOSurfaceGetUseCount"], главныйАктор: true)
    }
}
#endif
