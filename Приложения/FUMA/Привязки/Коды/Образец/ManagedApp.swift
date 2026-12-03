// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ManagedApp

@MainActor func примерManagedApp(_ числа: inout [String: String]) {
    числа["ManagedApp.ManagedAppConfigurationDecodingErrorCode.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in ManagedAppConfigurationDecodingErrorCode(rawValue: n)?.rawValue }
}
