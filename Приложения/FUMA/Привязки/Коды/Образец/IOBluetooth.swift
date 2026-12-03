// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOBluetooth

@MainActor func примерIOBluetooth(_ числа: inout [String: String]) {
    числа["IOBluetooth.IOBluetoothHandsFreeAudioGatewayFeatures.init(rawValue:UInt32)"] = String(IOBluetoothHandsFreeAudioGatewayFeatures.attachedNumberToVoiceTag.rawValue as UInt32)
    числа["IOBluetooth.IOBluetoothHandsFreeCallHoldModes.init(rawValue:UInt)"] = String(IOBluetoothHandsFreeCallHoldModes.mode0.rawValue as UInt)
    числа["IOBluetooth.IOBluetoothHandsFreeCodecID.init(rawValue:UInt8)"] = String(IOBluetoothHandsFreeCodecID.IDAACELD.rawValue as UInt8)
    числа["IOBluetooth.IOBluetoothHandsFreeDeviceFeatures.init(rawValue:UInt32)"] = String(IOBluetoothHandsFreeDeviceFeatures.cliPresentation.rawValue as UInt32)
    числа["IOBluetooth.IOBluetoothHandsFreePDUMessageStatus.init(rawValue:UInt)"] = String(IOBluetoothHandsFreePDUMessageStatus.statusAll.rawValue as UInt)
    числа["IOBluetooth.IOBluetoothHandsFreeSMSSupport.init(rawValue:UInt)"] = String(IOBluetoothHandsFreeSMSSupport.manufactureSpecificSMSSupport.rawValue as UInt)
    числа["IOBluetooth.IOBluetoothSMSMode.init(rawValue:UInt)"] = String(IOBluetoothSMSMode.PDU.rawValue as UInt)
}
