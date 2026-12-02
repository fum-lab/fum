// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImagePlayground
import PencilKit

extension КаталогAPI {
    mutating func модуль400() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundConcept.drawing(PencilKit.PKDrawing)", "ImagePlaygroundConcept", "{ ImagePlaygroundConcept.drawing($0) } as @MainActor @Sendable (PencilKit.PKDrawing) -> ImagePlaygroundConcept", { ImagePlaygroundConcept.drawing($0) } as @MainActor @Sendable (PencilKit.PKDrawing) -> ImagePlaygroundConcept, зависимости: ["PencilKit"], главныйАктор: true)
    }
}
