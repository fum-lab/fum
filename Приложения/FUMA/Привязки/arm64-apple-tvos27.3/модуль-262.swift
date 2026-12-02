// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents
import IntentsUI

extension КаталогAPI {
    mutating func модуль262() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IntentsUI.INImage.imageSize(for:Intents.INIntentResponse)", "CGSize", "{ Intents.INImage.imageSize(for: $0) } as @MainActor @Sendable (Intents.INIntentResponse) -> CGSize", { Intents.INImage.imageSize(for: $0) } as @MainActor @Sendable (Intents.INIntentResponse) -> CGSize, зависимости: ["Intents"], главныйАктор: true)
    }
}
