// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ExternalAccessory
import Foundation

@MainActor func примерExternalAccessory(_ числа: inout [String: String]) {
    числа["ExternalAccessory.EABluetoothAccessoryPickerError.Code.init(rawValue:Int)"] = String(EABluetoothAccessoryPickerError.Code.alreadyConnected.rawValue as Int)
    числа["ExternalAccessory.EAWiFiUnconfiguredAccessoryBrowserState.init(rawValue:Int)"] = String(EAWiFiUnconfiguredAccessoryBrowserState.configuring.rawValue as Int)
    числа["ExternalAccessory.EAWiFiUnconfiguredAccessoryConfigurationStatus.init(rawValue:Int)"] = String(EAWiFiUnconfiguredAccessoryConfigurationStatus.failed.rawValue as Int)
    числа["ExternalAccessory.EAWiFiUnconfiguredAccessoryProperties.init(rawValue:UInt)"] = String(EAWiFiUnconfiguredAccessoryProperties.propertySupportsAirPlay.rawValue as UInt)
}
