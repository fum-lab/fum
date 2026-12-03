// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Automator
import Foundation

@MainActor func примерAutomator(_ числа: inout [String: String]) {
    числа["Automator.AMError.Code.init(rawValue:Int)"] = String(AMError.Code.actionApplicationResourceError.rawValue as Int)
    числа["Automator.AMLogLevel.init(rawValue:UInt)"] = String(AMLogLevel.debug.rawValue as UInt)
}
