// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ManagedApp

@MainActor func примерManagedApp(_ значения: inout [String: String]) {
    значения["ManagedApp.ManagedAppConfigurationDecodingErrorCode.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in ManagedAppConfigurationDecodingErrorCode(rawValue: n)?.rawValue }
}
