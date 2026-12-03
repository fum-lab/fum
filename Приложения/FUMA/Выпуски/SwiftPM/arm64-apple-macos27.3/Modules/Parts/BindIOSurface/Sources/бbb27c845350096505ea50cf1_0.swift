// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetHeight

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbb27c845350096505ea50cf1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetHeight(IOSurfaceRef)", "Int", "IOSurfaceGetHeight as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetHeight as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetHeight"], главныйАктор: true)
    }
}
#endif
