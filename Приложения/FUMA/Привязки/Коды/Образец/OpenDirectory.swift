// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OpenDirectory

@MainActor func примерOpenDirectory(_ значения: inout [String: String]) {
    значения["OpenDirectory.ODFrameworkErrors.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ODFrameworkErrors(rawValue: n).rawValue }
}
