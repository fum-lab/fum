// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import tidy

@MainActor func примерtidy(_ значения: inout [String: String]) {
    значения["tidy.Bool.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in Bool(rawValue: n).rawValue }
    значения["tidy.TidyAttrId.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyAttrId(rawValue: n).rawValue }
    значения["tidy.TidyConfigCategory.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyConfigCategory(rawValue: n).rawValue }
    значения["tidy.TidyDoctypeModes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyDoctypeModes(rawValue: n).rawValue }
    значения["tidy.TidyDupAttrModes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyDupAttrModes(rawValue: n).rawValue }
    значения["tidy.TidyLineEnding.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyLineEnding(rawValue: n).rawValue }
    значения["tidy.TidyNodeType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyNodeType(rawValue: n).rawValue }
    значения["tidy.TidyOptionId.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyOptionId(rawValue: n).rawValue }
    значения["tidy.TidyOptionType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyOptionType(rawValue: n).rawValue }
    значения["tidy.TidyReportLevel.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyReportLevel(rawValue: n).rawValue }
    значения["tidy.TidyTagId.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyTagId(rawValue: n).rawValue }
    значения["tidy.TidyTriState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in TidyTriState(rawValue: n).rawValue }
}
