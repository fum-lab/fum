// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImagePlayground
import PencilKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc6c5f00a44adc7c1f7fc171f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundConcept.drawing(PencilKit.PKDrawing)", "ImagePlaygroundConcept", "{ ImagePlaygroundConcept.drawing($0) } as @MainActor @Sendable (PencilKit.PKDrawing) -> ImagePlaygroundConcept", { ImagePlaygroundConcept.drawing($0) } as @MainActor @Sendable (PencilKit.PKDrawing) -> ImagePlaygroundConcept, зависимости: ["PencilKit"], главныйАктор: true)
    }
}
#endif
