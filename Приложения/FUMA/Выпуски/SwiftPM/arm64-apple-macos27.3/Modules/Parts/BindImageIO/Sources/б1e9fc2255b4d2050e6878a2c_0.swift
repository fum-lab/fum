// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ImageIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1e9fc2255b4d2050e6878a2c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageIO.CGImageSourceUpdateDataProvider(CGImageSource,CoreGraphics.CGDataProvider,Bool)", "Void", "ImageIO.CGImageSourceUpdateDataProvider as @MainActor @Sendable (CGImageSource, CoreGraphics.CGDataProvider, Bool) -> Void", ImageIO.CGImageSourceUpdateDataProvider as @MainActor @Sendable (CGImageSource, CoreGraphics.CGDataProvider, Bool) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
