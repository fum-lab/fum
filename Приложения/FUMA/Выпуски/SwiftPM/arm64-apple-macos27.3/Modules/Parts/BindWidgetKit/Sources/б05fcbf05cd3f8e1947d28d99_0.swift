// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б05fcbf05cd3f8e1947d28d99_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.WidgetInfo.configuration(WidgetInfo)", "Intents.INIntent?", "{ $0.configuration } as @MainActor @Sendable (WidgetInfo) -> Intents.INIntent?", { $0.configuration } as @MainActor @Sendable (WidgetInfo) -> Intents.INIntent?, зависимости: ["Intents"], главныйАктор: true)
    }
}
#endif
