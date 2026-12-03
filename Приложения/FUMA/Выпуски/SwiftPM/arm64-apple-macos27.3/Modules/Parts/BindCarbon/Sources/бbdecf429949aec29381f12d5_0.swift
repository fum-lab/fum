// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Carbon
import CoreGraphics
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbdecf429949aec29381f12d5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Carbon.HIThemeEndFocus(CoreGraphics.CGContext)", "Darwin.OSStatus", "Carbon.HIThemeEndFocus as @MainActor @Sendable (CoreGraphics.CGContext) -> Darwin.OSStatus", Carbon.HIThemeEndFocus as @MainActor @Sendable (CoreGraphics.CGContext) -> Darwin.OSStatus, зависимости: ["CoreGraphics", "Darwin"], главныйАктор: true)
    }
}
#endif
