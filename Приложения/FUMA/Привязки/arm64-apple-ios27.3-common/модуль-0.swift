// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation

extension КаталогAPI {
    mutating func модуль0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NSAttributedString.length(NSAttributedString)", "Int", "{ $0.length } as @MainActor @Sendable (NSAttributedString) -> Int", { $0.length } as @MainActor @Sendable (NSAttributedString) -> Int, главныйАктор: true)
    }
}
