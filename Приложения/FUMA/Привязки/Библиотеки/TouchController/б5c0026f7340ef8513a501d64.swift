// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import TouchController

extension КаталогAPI {
    mutating func б5c0026f7340ef8513a501d64() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TouchController.TCControlImage.tintColor(TCControlImage)", "CoreGraphics.CGColor", "{ $0.tintColor } as @MainActor @Sendable (TCControlImage) -> CoreGraphics.CGColor", { $0.tintColor } as @MainActor @Sendable (TCControlImage) -> CoreGraphics.CGColor, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("TouchController.TCControlImage.tintColor(TCControlImage,CoreGraphics.CGColor) set", "Void", "{ $0.tintColor = $1 } as @MainActor @Sendable (inout TCControlImage, CoreGraphics.CGColor) -> Void", { $0.tintColor = $1 } as @MainActor @Sendable (inout TCControlImage, CoreGraphics.CGColor) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
