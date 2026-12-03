// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CarKey
import Foundation

@MainActor func примерCarKey(_ значения: inout [String: String]) {
    значения["CarKey.ActionIdentifier.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in ActionIdentifier(rawValue: n).rawValue }
    значения["CarKey.ExecutionStatus.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in ExecutionStatus(rawValue: n).rawValue }
    значения["CarKey.FunctionIdentifier.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in FunctionIdentifier(rawValue: n).rawValue }
    значения["CarKey.FunctionStatus.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in FunctionStatus(rawValue: n).rawValue }
}
