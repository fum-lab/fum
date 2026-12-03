// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetBytesPerRow

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf803786805d9cb1d58ec76ec_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetBytesPerRow(IOSurfaceRef)", "Int", "IOSurfaceGetBytesPerRow as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetBytesPerRow as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetBytesPerRow"], главныйАктор: true)
    }
}
#endif
