// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation

extension КаталогAPI {
    mutating func б2ce4f65346085c07195d743e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NumberFormatter.localizedString(from:NSNumber,number:NumberFormatter.Style)", "String", "{ NumberFormatter.localizedString(from: $0, number: $1) } as @MainActor @Sendable (NSNumber, NumberFormatter.Style) -> String", { NumberFormatter.localizedString(from: $0, number: $1) } as @MainActor @Sendable (NSNumber, NumberFormatter.Style) -> String, главныйАктор: true)
        добавить("Foundation.NumberFormatter.maximum(NumberFormatter)", "NSNumber?", "{ $0.maximum } as @MainActor @Sendable (NumberFormatter) -> NSNumber?", { $0.maximum } as @MainActor @Sendable (NumberFormatter) -> NSNumber?, главныйАктор: true)
        добавитьИзменение("Foundation.NumberFormatter.maximum(NumberFormatter,NSNumber?) set", "Void", "{ $0.maximum = $1 } as @MainActor @Sendable (inout NumberFormatter, NSNumber?) -> Void", { $0.maximum = $1 } as @MainActor @Sendable (inout NumberFormatter, NSNumber?) -> Void, главныйАктор: true)
        добавить("Foundation.NumberFormatter.minimum(NumberFormatter)", "NSNumber?", "{ $0.minimum } as @MainActor @Sendable (NumberFormatter) -> NSNumber?", { $0.minimum } as @MainActor @Sendable (NumberFormatter) -> NSNumber?, главныйАктор: true)
        добавитьИзменение("Foundation.NumberFormatter.minimum(NumberFormatter,NSNumber?) set", "Void", "{ $0.minimum = $1 } as @MainActor @Sendable (inout NumberFormatter, NSNumber?) -> Void", { $0.minimum = $1 } as @MainActor @Sendable (inout NumberFormatter, NSNumber?) -> Void, главныйАктор: true)
        добавить("Foundation.NumberFormatter.multiplier(NumberFormatter)", "NSNumber?", "{ $0.multiplier } as @MainActor @Sendable (NumberFormatter) -> NSNumber?", { $0.multiplier } as @MainActor @Sendable (NumberFormatter) -> NSNumber?, главныйАктор: true)
        добавитьИзменение("Foundation.NumberFormatter.multiplier(NumberFormatter,NSNumber?) set", "Void", "{ $0.multiplier = $1 } as @MainActor @Sendable (inout NumberFormatter, NSNumber?) -> Void", { $0.multiplier = $1 } as @MainActor @Sendable (inout NumberFormatter, NSNumber?) -> Void, главныйАктор: true)
        добавить("Foundation.NumberFormatter.number(NumberFormatter,String)", "NSNumber?", "{ $0.number(from: $1) } as @MainActor @Sendable (NumberFormatter, String) -> NSNumber?", { $0.number(from: $1) } as @MainActor @Sendable (NumberFormatter, String) -> NSNumber?, главныйАктор: true)
        добавить("Foundation.NumberFormatter.string(NumberFormatter,NSNumber)", "String?", "{ $0.string(from: $1) } as @MainActor @Sendable (NumberFormatter, NSNumber) -> String?", { $0.string(from: $1) } as @MainActor @Sendable (NumberFormatter, NSNumber) -> String?, главныйАктор: true)
    }
}
