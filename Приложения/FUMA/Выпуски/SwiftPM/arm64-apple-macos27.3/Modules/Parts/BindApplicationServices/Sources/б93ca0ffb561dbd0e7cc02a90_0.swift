// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import CoreGraphics
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б93ca0ffb561dbd0e7cc02a90_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ApplicationServices.HIShapeReplacePathInCGContext(HIShape,CoreGraphics.CGContext)", "Darwin.OSStatus", "ApplicationServices.HIShapeReplacePathInCGContext as @MainActor @Sendable (HIShape, CoreGraphics.CGContext) -> Darwin.OSStatus", ApplicationServices.HIShapeReplacePathInCGContext as @MainActor @Sendable (HIShape, CoreGraphics.CGContext) -> Darwin.OSStatus, зависимости: ["CoreGraphics", "Darwin"], главныйАктор: true)
    }
}
#endif
