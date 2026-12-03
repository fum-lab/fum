// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Runtime

@MainActor func примерRuntime(_ числа: inout [String: String]) {
    числа["Runtime.Backtrace.SymbolicationOptions.init(rawValue:Int)"] = String(Backtrace.SymbolicationOptions.default.rawValue as Int)
    числа["Runtime.SectionCharacteristics.init(rawValue:UInt32)"] = String(SectionCharacteristics.code.rawValue as UInt32)
}
