// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Tcl

@MainActor func примерTcl(_ значения: inout [String: String]) {
    значения["Tcl.Tcl_PathType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Tcl_PathType(rawValue: n).rawValue }
    значения["Tcl.Tcl_QueuePosition.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Tcl_QueuePosition(rawValue: n).rawValue }
    значения["Tcl.Tcl_ValueType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Tcl_ValueType(rawValue: n).rawValue }
}
