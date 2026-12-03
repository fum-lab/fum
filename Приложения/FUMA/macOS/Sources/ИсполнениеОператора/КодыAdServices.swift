// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AdServices
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAdServices() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AdServices.AAAttributionError.Code.rawValue(AAAttributionError.Code)", "Int", "{ $0.rawValue } as @Sendable (AAAttributionError.Code) -> Int", { $0.rawValue } as @Sendable (AAAttributionError.Code) -> Int)
    }
}
#endif
