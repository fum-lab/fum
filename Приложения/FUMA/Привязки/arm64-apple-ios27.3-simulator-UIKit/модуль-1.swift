// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Swift

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Swift.min<Int>(Int,Int)", "Int", "{ Swift.min($0, $1) } as @Sendable (Int, Int) -> Int", { Swift.min($0, $1) } as @Sendable (Int, Int) -> Int)
    }
}
