// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import Carbon
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2b7d9a8c0d39ceebd25e42e1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Carbon.FontSelectionQDStyle.size(FontSelectionQDStyle)", "ApplicationServices.FMFontSize", "{ $0.size } as @Sendable (FontSelectionQDStyle) -> ApplicationServices.FMFontSize", { $0.size } as @Sendable (FontSelectionQDStyle) -> ApplicationServices.FMFontSize, зависимости: ["ApplicationServices"])
        добавить("Carbon.IndicatorDragConstraint.axis(IndicatorDragConstraint)", "ApplicationServices.DragConstraint", "{ $0.axis } as @Sendable (IndicatorDragConstraint) -> ApplicationServices.DragConstraint", { $0.axis } as @Sendable (IndicatorDragConstraint) -> ApplicationServices.DragConstraint, зависимости: ["ApplicationServices"])
    }
}
#endif
