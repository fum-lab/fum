// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import networkext

@MainActor func примерnetworkext(_ значения: inout [String: String]) {
    значения["networkext.ne_socket_attribution_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ne_socket_attribution_t(rawValue: n).rawValue }
}
