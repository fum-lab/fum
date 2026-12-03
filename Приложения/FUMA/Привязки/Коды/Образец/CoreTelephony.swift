// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreTelephony
import Foundation

@MainActor func примерCoreTelephony(_ значения: inout [String: String]) {
    значения["CoreTelephony.CTCellularDataRestrictedState.init(rawValue:UInt)"] = String(CTCellularDataRestrictedState.notRestricted.rawValue as UInt)
    значения["CoreTelephony.CTCellularPlanCapability.init(rawValue:Int)"] = String(CTCellularPlanCapability.dataAndVoice.rawValue as Int)
    значения["CoreTelephony.CTCellularPlanProvisioningAddPlanResult.init(rawValue:UInt)"] = String(CTCellularPlanProvisioningAddPlanResult.cancel.rawValue as UInt)
}
