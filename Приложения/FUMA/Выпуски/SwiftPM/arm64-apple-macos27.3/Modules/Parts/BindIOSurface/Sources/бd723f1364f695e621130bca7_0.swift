// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceGetPropertyMaximum

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd723f1364f695e621130bca7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceGetPropertyMaximum(CoreFoundation.CFString)", "Int", "IOSurfaceGetPropertyMaximum as @MainActor @Sendable (CoreFoundation.CFString) -> Int", IOSurfaceGetPropertyMaximum as @MainActor @Sendable (CoreFoundation.CFString) -> Int, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceGetPropertyMaximum"], главныйАктор: true)
    }
}
#endif
