// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreMIDI
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreMIDI() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreMIDI.MIDICICategoryOptions.rawValue(MIDICICategoryOptions)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICICategoryOptions) -> UInt8", { $0.rawValue } as @Sendable (MIDICICategoryOptions) -> UInt8)
        добавить("CoreMIDI.MIDICIDeviceManager.DictionaryKey.rawValue(MIDICIDeviceManager.DictionaryKey)", "String", "{ $0.rawValue } as @Sendable (MIDICIDeviceManager.DictionaryKey) -> String", { $0.rawValue } as @Sendable (MIDICIDeviceManager.DictionaryKey) -> String)
        добавить("CoreMIDI.MIDICIDeviceType.rawValue(MIDICIDeviceType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIDeviceType) -> UInt8", { $0.rawValue } as @Sendable (MIDICIDeviceType) -> UInt8)
        добавить("CoreMIDI.MIDICIManagementMessageType.rawValue(MIDICIManagementMessageType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIManagementMessageType) -> UInt8", { $0.rawValue } as @Sendable (MIDICIManagementMessageType) -> UInt8)
        добавить("CoreMIDI.MIDICIProcessInquiryMessageType.rawValue(MIDICIProcessInquiryMessageType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIProcessInquiryMessageType) -> UInt8", { $0.rawValue } as @Sendable (MIDICIProcessInquiryMessageType) -> UInt8)
        добавить("CoreMIDI.MIDICIProfileMessageType.rawValue(MIDICIProfileMessageType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIProfileMessageType) -> UInt8", { $0.rawValue } as @Sendable (MIDICIProfileMessageType) -> UInt8)
        добавить("CoreMIDI.MIDICIProfileType.rawValue(MIDICIProfileType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIProfileType) -> UInt8", { $0.rawValue } as @Sendable (MIDICIProfileType) -> UInt8)
        добавить("CoreMIDI.MIDICIPropertyExchangeMessageType.rawValue(MIDICIPropertyExchangeMessageType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIPropertyExchangeMessageType) -> UInt8", { $0.rawValue } as @Sendable (MIDICIPropertyExchangeMessageType) -> UInt8)
        добавить("CoreMIDI.MIDICIPropertyExchangeRequestID.rawValue(MIDICIPropertyExchangeRequestID)", "UInt8", "{ $0.rawValue } as @Sendable (MIDICIPropertyExchangeRequestID) -> UInt8", { $0.rawValue } as @Sendable (MIDICIPropertyExchangeRequestID) -> UInt8)
        добавить("CoreMIDI.MIDICVStatus.rawValue(MIDICVStatus)", "UInt32", "{ $0.rawValue } as @Sendable (MIDICVStatus) -> UInt32", { $0.rawValue } as @Sendable (MIDICVStatus) -> UInt32)
        добавить("CoreMIDI.MIDIMessageType.rawValue(MIDIMessageType)", "UInt32", "{ $0.rawValue } as @Sendable (MIDIMessageType) -> UInt32", { $0.rawValue } as @Sendable (MIDIMessageType) -> UInt32)
        добавить("CoreMIDI.MIDINetworkConnectionPolicy.rawValue(MIDINetworkConnectionPolicy)", "UInt", "{ $0.rawValue } as @Sendable (MIDINetworkConnectionPolicy) -> UInt", { $0.rawValue } as @Sendable (MIDINetworkConnectionPolicy) -> UInt)
        добавить("CoreMIDI.MIDINoteAttribute.rawValue(MIDINoteAttribute)", "UInt8", "{ $0.rawValue } as @Sendable (MIDINoteAttribute) -> UInt8", { $0.rawValue } as @Sendable (MIDINoteAttribute) -> UInt8)
        добавить("CoreMIDI.MIDINotificationMessageID.rawValue(MIDINotificationMessageID)", "Int32", "{ $0.rawValue } as @Sendable (MIDINotificationMessageID) -> Int32", { $0.rawValue } as @Sendable (MIDINotificationMessageID) -> Int32)
        добавить("CoreMIDI.MIDIObjectType.rawValue(MIDIObjectType)", "Int32", "{ $0.rawValue } as @Sendable (MIDIObjectType) -> Int32", { $0.rawValue } as @Sendable (MIDIObjectType) -> Int32)
        добавить("CoreMIDI.MIDIPerNoteManagementOptions.rawValue(MIDIPerNoteManagementOptions)", "UInt8", "{ $0.rawValue } as @Sendable (MIDIPerNoteManagementOptions) -> UInt8", { $0.rawValue } as @Sendable (MIDIPerNoteManagementOptions) -> UInt8)
        добавить("CoreMIDI.MIDIProgramChangeOptions.rawValue(MIDIProgramChangeOptions)", "UInt8", "{ $0.rawValue } as @Sendable (MIDIProgramChangeOptions) -> UInt8", { $0.rawValue } as @Sendable (MIDIProgramChangeOptions) -> UInt8)
        добавить("CoreMIDI.MIDIProtocolID.rawValue(MIDIProtocolID)", "Int32", "{ $0.rawValue } as @Sendable (MIDIProtocolID) -> Int32", { $0.rawValue } as @Sendable (MIDIProtocolID) -> Int32)
        добавить("CoreMIDI.MIDISysExStatus.rawValue(MIDISysExStatus)", "UInt32", "{ $0.rawValue } as @Sendable (MIDISysExStatus) -> UInt32", { $0.rawValue } as @Sendable (MIDISysExStatus) -> UInt32)
        добавить("CoreMIDI.MIDISystemStatus.rawValue(MIDISystemStatus)", "UInt32", "{ $0.rawValue } as @Sendable (MIDISystemStatus) -> UInt32", { $0.rawValue } as @Sendable (MIDISystemStatus) -> UInt32)
        добавить("CoreMIDI.MIDITransformControlType.rawValue(MIDITransformControlType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDITransformControlType) -> UInt8", { $0.rawValue } as @Sendable (MIDITransformControlType) -> UInt8)
        добавить("CoreMIDI.MIDITransformType.rawValue(MIDITransformType)", "UInt16", "{ $0.rawValue } as @Sendable (MIDITransformType) -> UInt16", { $0.rawValue } as @Sendable (MIDITransformType) -> UInt16)
        добавить("CoreMIDI.MIDIUMPCIObjectBackingType.rawValue(MIDIUMPCIObjectBackingType)", "UInt8", "{ $0.rawValue } as @Sendable (MIDIUMPCIObjectBackingType) -> UInt8", { $0.rawValue } as @Sendable (MIDIUMPCIObjectBackingType) -> UInt8)
        добавить("CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.rawValue(MIDIUMPEndpointManager.DictionaryKey)", "String", "{ $0.rawValue } as @Sendable (MIDIUMPEndpointManager.DictionaryKey) -> String", { $0.rawValue } as @Sendable (MIDIUMPEndpointManager.DictionaryKey) -> String)
        добавить("CoreMIDI.MIDIUMPFunctionBlockDirection.rawValue(MIDIUMPFunctionBlockDirection)", "Int32", "{ $0.rawValue } as @Sendable (MIDIUMPFunctionBlockDirection) -> Int32", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockDirection) -> Int32)
        добавить("CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.rawValue(MIDIUMPFunctionBlockMIDI1Info)", "Int32", "{ $0.rawValue } as @Sendable (MIDIUMPFunctionBlockMIDI1Info) -> Int32", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockMIDI1Info) -> Int32)
        добавить("CoreMIDI.MIDIUMPFunctionBlockUIHint.rawValue(MIDIUMPFunctionBlockUIHint)", "Int32", "{ $0.rawValue } as @Sendable (MIDIUMPFunctionBlockUIHint) -> Int32", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockUIHint) -> Int32)
        добавить("CoreMIDI.MIDIUMPProtocolOptions.rawValue(MIDIUMPProtocolOptions)", "UInt8", "{ $0.rawValue } as @Sendable (MIDIUMPProtocolOptions) -> UInt8", { $0.rawValue } as @Sendable (MIDIUMPProtocolOptions) -> UInt8)
        добавить("CoreMIDI.MIDIUtilityStatus.rawValue(MIDIUtilityStatus)", "UInt32", "{ $0.rawValue } as @Sendable (MIDIUtilityStatus) -> UInt32", { $0.rawValue } as @Sendable (MIDIUtilityStatus) -> UInt32)
        добавить("CoreMIDI.UMPStreamMessageFormat.rawValue(UMPStreamMessageFormat)", "UInt8", "{ $0.rawValue } as @Sendable (UMPStreamMessageFormat) -> UInt8", { $0.rawValue } as @Sendable (UMPStreamMessageFormat) -> UInt8)
        добавить("CoreMIDI.UMPStreamMessageStatus.rawValue(UMPStreamMessageStatus)", "UInt32", "{ $0.rawValue } as @Sendable (UMPStreamMessageStatus) -> UInt32", { $0.rawValue } as @Sendable (UMPStreamMessageStatus) -> UInt32)
    }
}
#endif
