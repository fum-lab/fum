// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetID

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9f1e74d9d8358a934bce670a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetID(IOSurfaceRef)", "IOSurfaceID", "IOSurfaceGetID as @MainActor @Sendable (IOSurfaceRef) -> IOSurfaceID", IOSurfaceGetID as @MainActor @Sendable (IOSurfaceRef) -> IOSurfaceID, зависимости: ["func IOSurface.IOSurfaceGetID"], главныйАктор: true)
    }
}
#endif
