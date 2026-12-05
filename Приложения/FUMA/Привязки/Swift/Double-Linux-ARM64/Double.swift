// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Swift

extension КаталогAPI {
    mutating func `подключитьDoubleLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Swift.Double.*(Double,Double)", "Double", "{ $0 * $1 } as @Sendable (Double, Double) -> Double", { $0 * $1 } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.+(Double,Double)", "Double", "{ $0 + $1 } as @Sendable (Double, Double) -> Double", { $0 + $1 } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.-(Double,Double)", "Double", "{ $0 - $1 } as @Sendable (Double, Double) -> Double", { $0 - $1 } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double./(Double,Double)", "Double", "{ $0 / $1 } as @Sendable (Double, Double) -> Double", { $0 / $1 } as @Sendable (Double, Double) -> Double)
    }
}
