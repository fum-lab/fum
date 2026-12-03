// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыNetwork() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)", "UInt8", "{ $0.rawValue } as @Sendable (nw_parameters_attribution_t) -> UInt8", { $0.rawValue } as @Sendable (nw_parameters_attribution_t) -> UInt8)
    }
}
#endif
