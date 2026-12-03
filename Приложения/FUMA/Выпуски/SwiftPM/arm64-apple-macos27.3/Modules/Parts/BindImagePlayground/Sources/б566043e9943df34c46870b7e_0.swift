// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ImagePlayground

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б566043e9943df34c46870b7e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundConcept.image(CoreGraphics.CGImage)", "ImagePlaygroundConcept", "{ ImagePlaygroundConcept.image($0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> ImagePlaygroundConcept", { ImagePlaygroundConcept.image($0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> ImagePlaygroundConcept, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
