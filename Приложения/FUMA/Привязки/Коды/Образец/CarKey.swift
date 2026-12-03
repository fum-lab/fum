// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CarKey
import Foundation

@MainActor func примерCarKey(_ числа: inout [String: String]) {
    числа["CarKey.ActionIdentifier.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in ActionIdentifier(rawValue: n).rawValue }
    числа["CarKey.ExecutionStatus.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in ExecutionStatus(rawValue: n).rawValue }
    числа["CarKey.FunctionIdentifier.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in FunctionIdentifier(rawValue: n).rawValue }
    числа["CarKey.FunctionStatus.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in FunctionStatus(rawValue: n).rawValue }
}
