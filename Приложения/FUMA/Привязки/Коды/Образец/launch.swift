// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import launch

@MainActor func примерlaunch(_ значения: inout [String: String]) {
    значения["launch.launch_data_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in launch_data_type_t(rawValue: n).rawValue }
}
