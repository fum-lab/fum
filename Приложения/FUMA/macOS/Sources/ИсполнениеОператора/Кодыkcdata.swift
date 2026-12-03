// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import kcdata

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыkcdata() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("kcdata.mte_info_cell_state_t.rawValue(mte_info_cell_state_t)", "UInt8", "{ $0.rawValue } as @Sendable (mte_info_cell_state_t) -> UInt8", { $0.rawValue } as @Sendable (mte_info_cell_state_t) -> UInt8)
    }
}
#endif
