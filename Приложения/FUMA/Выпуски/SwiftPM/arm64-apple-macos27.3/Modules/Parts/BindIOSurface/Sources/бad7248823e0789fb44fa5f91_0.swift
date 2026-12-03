// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetPropertyAlignment

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бad7248823e0789fb44fa5f91_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetPropertyAlignment(CoreFoundation.CFString)", "Int", "IOSurfaceGetPropertyAlignment as @MainActor @Sendable (CoreFoundation.CFString) -> Int", IOSurfaceGetPropertyAlignment as @MainActor @Sendable (CoreFoundation.CFString) -> Int, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceGetPropertyAlignment"], главныйАктор: true)
    }
}
#endif
