// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ScreenTime

@MainActor func примерScreenTime(_ значения: inout [String: String]) {
    значения["ScreenTime.STWebHistory.ProfileIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in STWebHistory.ProfileIdentifier(rawValue: n).rawValue }
}
