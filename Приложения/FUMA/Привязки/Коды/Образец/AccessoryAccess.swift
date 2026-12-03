// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AccessoryAccess
import Foundation

@MainActor func примерAccessoryAccess(_ значения: inout [String: String]) {
    значения["AccessoryAccess.AAError.Code.init(rawValue:Int)"] = String(AAError.Code.accessoryListenerAlreadyRegistered.rawValue as Int)
    значения["AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.init(rawValue:Int)"] = String(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.matchAll.rawValue as Int)
}
