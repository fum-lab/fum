// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import StoreKit

@MainActor func примерStoreKit(_ числа: inout [String: String]) {
    числа["StoreKit.SKError.Code.init(rawValue:Int)"] = String(SKError.Code.clientInvalid.rawValue as Int)
}
