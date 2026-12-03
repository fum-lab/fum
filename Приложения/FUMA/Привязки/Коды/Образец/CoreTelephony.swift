// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreTelephony
import Foundation

@MainActor func примерCoreTelephony(_ числа: inout [String: String]) {
    числа["CoreTelephony.CTCellularDataRestrictedState.init(rawValue:UInt)"] = String(CTCellularDataRestrictedState.notRestricted.rawValue as UInt)
    числа["CoreTelephony.CTCellularPlanCapability.init(rawValue:Int)"] = String(CTCellularPlanCapability.dataAndVoice.rawValue as Int)
    числа["CoreTelephony.CTCellularPlanProvisioningAddPlanResult.init(rawValue:UInt)"] = String(CTCellularPlanProvisioningAddPlanResult.cancel.rawValue as UInt)
}
