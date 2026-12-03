// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import vmnet

@MainActor func примерvmnet(_ числа: inout [String: String]) {
    числа["vmnet.interface_event_t.init(rawValue:UInt32)"] = String(interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE.rawValue as UInt32)
    числа["vmnet.operating_modes_t.init(rawValue:UInt32)"] = String(operating_modes_t.VMNET_BRIDGED_MODE.rawValue as UInt32)
    числа["vmnet.vmnet_return_t.init(rawValue:UInt32)"] = String(vmnet_return_t.VMNET_BUFFER_EXHAUSTED.rawValue as UInt32)
}
