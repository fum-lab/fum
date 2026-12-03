// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ServiceManagement

@MainActor func примерServiceManagement(_ значения: inout [String: String]) {
    значения["ServiceManagement.SMAppService.Status.init(rawValue:Int)"] = String(SMAppService.Status.enabled.rawValue as Int)
}
