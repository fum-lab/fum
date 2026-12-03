// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Darwin
import Foundation
import ImageIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf19f3687016967e6a3162e90_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageIO.CGImageSourceSetAllowableTypes(CoreFoundation.CFArray)", "Darwin.OSStatus", "ImageIO.CGImageSourceSetAllowableTypes as @MainActor @Sendable (CoreFoundation.CFArray) -> Darwin.OSStatus", ImageIO.CGImageSourceSetAllowableTypes as @MainActor @Sendable (CoreFoundation.CFArray) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
