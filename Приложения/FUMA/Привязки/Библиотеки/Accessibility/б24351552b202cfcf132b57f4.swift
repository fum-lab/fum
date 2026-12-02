// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Accessibility
import CoreGraphics
import Foundation

extension КаталогAPI {
    mutating func б24351552b202cfcf132b57f4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Accessibility.AXBrailleMap.present(AXBrailleMap,CoreGraphics.CGImage)", "Void", "{ $0.present($1) } as @MainActor @Sendable (AXBrailleMap, CoreGraphics.CGImage) -> Void", { $0.present($1) } as @MainActor @Sendable (AXBrailleMap, CoreGraphics.CGImage) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("Accessibility.AXNameFromColor(CoreGraphics.CGColor)", "String", "Accessibility.AXNameFromColor as @Sendable (CoreGraphics.CGColor) -> String", Accessibility.AXNameFromColor as @Sendable (CoreGraphics.CGColor) -> String, зависимости: ["CoreGraphics"])
    }
}
