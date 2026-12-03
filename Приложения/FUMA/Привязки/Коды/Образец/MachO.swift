// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MachO

@MainActor func примерMachO(_ числа: inout [String: String]) {
    числа["MachO.DYLD_BOOL.init(rawValue:UInt32)"] = String(DYLD_BOOL.FALSE.rawValue as UInt32)
}
