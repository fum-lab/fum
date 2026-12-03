// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import func IOSurface.IOSurfaceAlignProperty

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4e737ff9c702350c39af26b5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceAlignProperty(CoreFoundation.CFString,Int)", "Int", "IOSurfaceAlignProperty as @MainActor @Sendable (CoreFoundation.CFString, Int) -> Int", IOSurfaceAlignProperty as @MainActor @Sendable (CoreFoundation.CFString, Int) -> Int, зависимости: ["CoreFoundation", "func IOSurface.IOSurfaceAlignProperty"], главныйАктор: true)
    }
}
#endif
