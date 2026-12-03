// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PreferencePanes

@MainActor func примерPreferencePanes(_ числа: inout [String: String]) {
    числа["PreferencePanes.NSPreferencePaneUnselectReply.init(rawValue:UInt)"] = String(NSPreferencePaneUnselectReply.unselectCancel.rawValue as UInt)
}
