// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AccessoryAccess
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAccessoryAccess() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AccessoryAccess.AAError.Code.rawValue(AAError.Code)", "Int", "{ $0.rawValue } as @Sendable (AAError.Code) -> Int", { $0.rawValue } as @Sendable (AAError.Code) -> Int)
        добавить("AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.rawValue(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption)", "Int", "{ $0.rawValue } as @Sendable (AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption) -> Int", { $0.rawValue } as @Sendable (AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption) -> Int)
    }
}
#endif
