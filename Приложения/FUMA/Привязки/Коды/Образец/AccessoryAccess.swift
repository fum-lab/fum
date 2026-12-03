// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AccessoryAccess
import Foundation

@MainActor func примерAccessoryAccess(_ числа: inout [String: String]) {
    числа["AccessoryAccess.AAError.Code.init(rawValue:Int)"] = String(AAError.Code.accessoryListenerAlreadyRegistered.rawValue as Int)
    числа["AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.init(rawValue:Int)"] = String(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.matchAll.rawValue as Int)
}
