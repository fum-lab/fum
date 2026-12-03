// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Tcl

@MainActor func примерTcl(_ числа: inout [String: String]) {
    числа["Tcl.Tcl_PathType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Tcl_PathType(rawValue: n).rawValue }
    числа["Tcl.Tcl_QueuePosition.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Tcl_QueuePosition(rawValue: n).rawValue }
    числа["Tcl.Tcl_ValueType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Tcl_ValueType(rawValue: n).rawValue }
}
