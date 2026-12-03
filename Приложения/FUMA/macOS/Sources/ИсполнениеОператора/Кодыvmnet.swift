// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import vmnet

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыvmnet() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("vmnet.interface_event_t.rawValue(interface_event_t)", "UInt32", "{ $0.rawValue } as @Sendable (interface_event_t) -> UInt32", { $0.rawValue } as @Sendable (interface_event_t) -> UInt32)
        добавить("vmnet.operating_modes_t.rawValue(operating_modes_t)", "UInt32", "{ $0.rawValue } as @Sendable (operating_modes_t) -> UInt32", { $0.rawValue } as @Sendable (operating_modes_t) -> UInt32)
        добавить("vmnet.vmnet_return_t.rawValue(vmnet_return_t)", "UInt32", "{ $0.rawValue } as @Sendable (vmnet_return_t) -> UInt32", { $0.rawValue } as @Sendable (vmnet_return_t) -> UInt32)
    }
}
#endif
