// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ExternalAccessory
import Foundation

@MainActor func примерExternalAccessory(_ значения: inout [String: String]) {
    значения["ExternalAccessory.EABluetoothAccessoryPickerError.Code.init(rawValue:Int)"] = String(EABluetoothAccessoryPickerError.Code.alreadyConnected.rawValue as Int)
    значения["ExternalAccessory.EAWiFiUnconfiguredAccessoryBrowserState.init(rawValue:Int)"] = String(EAWiFiUnconfiguredAccessoryBrowserState.configuring.rawValue as Int)
    значения["ExternalAccessory.EAWiFiUnconfiguredAccessoryConfigurationStatus.init(rawValue:Int)"] = String(EAWiFiUnconfiguredAccessoryConfigurationStatus.failed.rawValue as Int)
    значения["ExternalAccessory.EAWiFiUnconfiguredAccessoryProperties.init(rawValue:UInt)"] = String(EAWiFiUnconfiguredAccessoryProperties.propertySupportsAirPlay.rawValue as UInt)
}
