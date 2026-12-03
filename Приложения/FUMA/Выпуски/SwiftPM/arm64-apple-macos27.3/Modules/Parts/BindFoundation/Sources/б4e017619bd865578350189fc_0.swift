// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4e017619bd865578350189fc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NumberFormatter.localizedString(from:NSNumber,number:NumberFormatter.Style)", "String", "{ NumberFormatter.localizedString(from: $0, number: $1) } as @Sendable (NSNumber, NumberFormatter.Style) -> String", { NumberFormatter.localizedString(from: $0, number: $1) } as @Sendable (NSNumber, NumberFormatter.Style) -> String)
        добавить("Foundation.NumberFormatter.maximum(NumberFormatter)", "NSNumber?", "{ $0.maximum } as @Sendable (NumberFormatter) -> NSNumber?", { $0.maximum } as @Sendable (NumberFormatter) -> NSNumber?)
        добавитьИзменение("Foundation.NumberFormatter.maximum(NumberFormatter,NSNumber?) set", "Void", "{ $0.maximum = $1 } as @Sendable (inout NumberFormatter, NSNumber?) -> Void", { $0.maximum = $1 } as @Sendable (inout NumberFormatter, NSNumber?) -> Void)
        добавить("Foundation.NumberFormatter.minimum(NumberFormatter)", "NSNumber?", "{ $0.minimum } as @Sendable (NumberFormatter) -> NSNumber?", { $0.minimum } as @Sendable (NumberFormatter) -> NSNumber?)
        добавитьИзменение("Foundation.NumberFormatter.minimum(NumberFormatter,NSNumber?) set", "Void", "{ $0.minimum = $1 } as @Sendable (inout NumberFormatter, NSNumber?) -> Void", { $0.minimum = $1 } as @Sendable (inout NumberFormatter, NSNumber?) -> Void)
        добавить("Foundation.NumberFormatter.multiplier(NumberFormatter)", "NSNumber?", "{ $0.multiplier } as @Sendable (NumberFormatter) -> NSNumber?", { $0.multiplier } as @Sendable (NumberFormatter) -> NSNumber?)
        добавитьИзменение("Foundation.NumberFormatter.multiplier(NumberFormatter,NSNumber?) set", "Void", "{ $0.multiplier = $1 } as @Sendable (inout NumberFormatter, NSNumber?) -> Void", { $0.multiplier = $1 } as @Sendable (inout NumberFormatter, NSNumber?) -> Void)
        добавить("Foundation.NumberFormatter.number(NumberFormatter,String)", "NSNumber?", "{ $0.number(from: $1) } as @Sendable (NumberFormatter, String) -> NSNumber?", { $0.number(from: $1) } as @Sendable (NumberFormatter, String) -> NSNumber?)
        добавить("Foundation.NumberFormatter.string(NumberFormatter,NSNumber)", "String?", "{ $0.string(from: $1) } as @Sendable (NumberFormatter, NSNumber) -> String?", { $0.string(from: $1) } as @Sendable (NumberFormatter, NSNumber) -> String?)
    }
}
#endif
