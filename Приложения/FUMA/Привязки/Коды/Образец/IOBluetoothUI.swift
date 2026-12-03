// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOBluetoothUI

@MainActor func примерIOBluetoothUI(_ значения: inout [String: String]) {
    значения["IOBluetoothUI.BluetoothKeyboardReturnType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in BluetoothKeyboardReturnType(rawValue: n).rawValue }
}
