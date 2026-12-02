// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents
import WidgetKit

extension КаталогAPI {
    mutating func модуль613() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.WidgetInfo.configuration(WidgetInfo)", "Intents.INIntent?", "{ $0.configuration } as @MainActor @Sendable (WidgetInfo) -> Intents.INIntent?", { $0.configuration } as @MainActor @Sendable (WidgetInfo) -> Intents.INIntent?, зависимости: ["Intents"], главныйАктор: true)
    }
}
