// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOBluetooth

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыIOBluetooth() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("IOBluetooth.IOBluetoothHandsFreeAudioGatewayFeatures.rawValue(IOBluetoothHandsFreeAudioGatewayFeatures)", "UInt32", "{ $0.rawValue } as @Sendable (IOBluetoothHandsFreeAudioGatewayFeatures) -> UInt32", { $0.rawValue } as @Sendable (IOBluetoothHandsFreeAudioGatewayFeatures) -> UInt32)
        добавить("IOBluetooth.IOBluetoothHandsFreeCallHoldModes.rawValue(IOBluetoothHandsFreeCallHoldModes)", "UInt", "{ $0.rawValue } as @Sendable (IOBluetoothHandsFreeCallHoldModes) -> UInt", { $0.rawValue } as @Sendable (IOBluetoothHandsFreeCallHoldModes) -> UInt)
        добавить("IOBluetooth.IOBluetoothHandsFreeCodecID.rawValue(IOBluetoothHandsFreeCodecID)", "UInt8", "{ $0.rawValue } as @Sendable (IOBluetoothHandsFreeCodecID) -> UInt8", { $0.rawValue } as @Sendable (IOBluetoothHandsFreeCodecID) -> UInt8)
        добавить("IOBluetooth.IOBluetoothHandsFreeDeviceFeatures.rawValue(IOBluetoothHandsFreeDeviceFeatures)", "UInt32", "{ $0.rawValue } as @Sendable (IOBluetoothHandsFreeDeviceFeatures) -> UInt32", { $0.rawValue } as @Sendable (IOBluetoothHandsFreeDeviceFeatures) -> UInt32)
        добавить("IOBluetooth.IOBluetoothHandsFreePDUMessageStatus.rawValue(IOBluetoothHandsFreePDUMessageStatus)", "UInt", "{ $0.rawValue } as @Sendable (IOBluetoothHandsFreePDUMessageStatus) -> UInt", { $0.rawValue } as @Sendable (IOBluetoothHandsFreePDUMessageStatus) -> UInt)
        добавить("IOBluetooth.IOBluetoothHandsFreeSMSSupport.rawValue(IOBluetoothHandsFreeSMSSupport)", "UInt", "{ $0.rawValue } as @Sendable (IOBluetoothHandsFreeSMSSupport) -> UInt", { $0.rawValue } as @Sendable (IOBluetoothHandsFreeSMSSupport) -> UInt)
        добавить("IOBluetooth.IOBluetoothSMSMode.rawValue(IOBluetoothSMSMode)", "UInt", "{ $0.rawValue } as @Sendable (IOBluetoothSMSMode) -> UInt", { $0.rawValue } as @Sendable (IOBluetoothSMSMode) -> UInt)
    }
}
#endif
