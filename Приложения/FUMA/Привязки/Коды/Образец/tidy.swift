// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import tidy

@MainActor func примерtidy(_ числа: inout [String: String]) {
    числа["tidy.Bool.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Bool(rawValue: n).rawValue }
    числа["tidy.TidyAttrId.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyAttrId(rawValue: n).rawValue }
    числа["tidy.TidyConfigCategory.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyConfigCategory(rawValue: n).rawValue }
    числа["tidy.TidyDoctypeModes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyDoctypeModes(rawValue: n).rawValue }
    числа["tidy.TidyDupAttrModes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyDupAttrModes(rawValue: n).rawValue }
    числа["tidy.TidyLineEnding.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyLineEnding(rawValue: n).rawValue }
    числа["tidy.TidyNodeType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyNodeType(rawValue: n).rawValue }
    числа["tidy.TidyOptionId.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyOptionId(rawValue: n).rawValue }
    числа["tidy.TidyOptionType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyOptionType(rawValue: n).rawValue }
    числа["tidy.TidyReportLevel.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyReportLevel(rawValue: n).rawValue }
    числа["tidy.TidyTagId.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyTagId(rawValue: n).rawValue }
    числа["tidy.TidyTriState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyTriState(rawValue: n).rawValue }
}
