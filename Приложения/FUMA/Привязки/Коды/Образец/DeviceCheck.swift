// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import DeviceCheck
import Foundation

@MainActor func примерDeviceCheck(_ числа: inout [String: String]) {
    числа["DeviceCheck.DCError.Code.init(rawValue:Int)"] = String(DCError.Code.featureUnsupported.rawValue as Int)
}
