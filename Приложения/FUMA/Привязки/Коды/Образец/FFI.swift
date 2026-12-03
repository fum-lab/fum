// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import FFI
import Foundation

@MainActor func примерFFI(_ значения: inout [String: String]) {
    значения["FFI.ffi_abi.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ffi_abi(rawValue: n).rawValue }
    значения["FFI.ffi_status.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ffi_status(rawValue: n).rawValue }
}
