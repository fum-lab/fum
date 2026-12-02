// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import Carbon
import Foundation

extension КаталогAPI {
    mutating func модуль108() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Carbon.FontSelectionQDStyle.size(FontSelectionQDStyle)", "ApplicationServices.FMFontSize", "{ $0.size } as @Sendable (FontSelectionQDStyle) -> ApplicationServices.FMFontSize", { $0.size } as @Sendable (FontSelectionQDStyle) -> ApplicationServices.FMFontSize, зависимости: ["ApplicationServices"])
        добавить("Carbon.IndicatorDragConstraint.axis(IndicatorDragConstraint)", "ApplicationServices.DragConstraint", "{ $0.axis } as @Sendable (IndicatorDragConstraint) -> ApplicationServices.DragConstraint", { $0.axis } as @Sendable (IndicatorDragConstraint) -> ApplicationServices.DragConstraint, зависимости: ["ApplicationServices"])
    }
}
