// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ExecutionPolicy
import Foundation

@MainActor func примерExecutionPolicy(_ значения: inout [String: String]) {
    значения["ExecutionPolicy.EPDeveloperToolStatus.init(rawValue:Int)"] = String(EPDeveloperToolStatus.authorized.rawValue as Int)
    значения["ExecutionPolicy.EPError.Code.init(rawValue:Int)"] = String(EPError.Code.generic.rawValue as Int)
}
