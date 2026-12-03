// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import libkern

@MainActor func примерlibkern(_ числа: inout [String: String]) {
    числа["libkern.OSThermalPressureLevel.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in OSThermalPressureLevel(rawValue: n).rawValue }
}
