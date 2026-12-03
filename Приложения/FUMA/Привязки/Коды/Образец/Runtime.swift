// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Runtime

@MainActor func примерRuntime(_ значения: inout [String: String]) {
    значения["Runtime.Backtrace.SymbolicationOptions.init(rawValue:Int)"] = String(Backtrace.SymbolicationOptions.default.rawValue as Int)
    значения["Runtime.SectionCharacteristics.init(rawValue:UInt32)"] = String(SectionCharacteristics.code.rawValue as UInt32)
}
