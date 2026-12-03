// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetAllocSize

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcc70d80be62b3ca863a2a2e3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetAllocSize(IOSurfaceRef)", "Int", "IOSurfaceGetAllocSize as @MainActor @Sendable (IOSurfaceRef) -> Int", IOSurfaceGetAllocSize as @MainActor @Sendable (IOSurfaceRef) -> Int, зависимости: ["func IOSurface.IOSurfaceGetAllocSize"], главныйАктор: true)
    }
}
#endif
