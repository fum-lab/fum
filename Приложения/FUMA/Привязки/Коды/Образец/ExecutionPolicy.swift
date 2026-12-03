// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ExecutionPolicy
import Foundation

@MainActor func примерExecutionPolicy(_ числа: inout [String: String]) {
    числа["ExecutionPolicy.EPDeveloperToolStatus.init(rawValue:Int)"] = String(EPDeveloperToolStatus.authorized.rawValue as Int)
    числа["ExecutionPolicy.EPError.Code.init(rawValue:Int)"] = String(EPError.Code.generic.rawValue as Int)
}
