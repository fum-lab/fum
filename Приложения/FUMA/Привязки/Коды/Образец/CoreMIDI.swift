// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMIDI
import Foundation

@MainActor func примерCoreMIDI(_ значения: inout [String: String]) {
    let _: UInt8.Type = MIDIUInteger4.self
    let _: UInt8.Type = MIDIUInteger7.self
    значения["CoreMIDI.MIDICICategoryOptions.init(rawValue:MIDIUInteger7)"] = String(MIDICICategoryOptions.processInquirySupported.rawValue as UInt8)
    значения["CoreMIDI.MIDICIDeviceManager.DictionaryKey.init(rawValue:String)"] = String(MIDICIDeviceManager.DictionaryKey.deviceObject.rawValue as String)
    значения["CoreMIDI.MIDICIDeviceType.init(rawValue:UInt8)"] = String(MIDICIDeviceType.legacyMIDI1.rawValue as UInt8)
    значения["CoreMIDI.MIDICIManagementMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIManagementMessageType.discovery.rawValue as UInt8)
    значения["CoreMIDI.MIDICIProcessInquiryMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIProcessInquiryMessageType.endOfMIDIMessageReport.rawValue as UInt8)
    значения["CoreMIDI.MIDICIProfileMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIProfileMessageType.detailsInquiry.rawValue as UInt8)
    значения["CoreMIDI.MIDICIProfileType.init(rawValue:UInt8)"] = String(MIDICIProfileType.functionBlock.rawValue as UInt8)
    значения["CoreMIDI.MIDICIPropertyExchangeMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIPropertyExchangeMessageType.inquiryGetPropertyData.rawValue as UInt8)
    значения["CoreMIDI.MIDICIPropertyExchangeRequestID.init(rawValue:UInt8)"] = подобрать { (n: UInt8) -> UInt8? in MIDICIPropertyExchangeRequestID(rawValue: n).rawValue }
    значения["CoreMIDI.MIDICVStatus.init(rawValue:UInt32)"] = String(MIDICVStatus.assignableControl.rawValue as UInt32)
    значения["CoreMIDI.MIDIMessageType.init(rawValue:UInt32)"] = String(MIDIMessageType.channelVoice1.rawValue as UInt32)
    значения["CoreMIDI.MIDINetworkConnectionPolicy.init(rawValue:UInt)"] = String(MIDINetworkConnectionPolicy.anyone.rawValue as UInt)
    значения["CoreMIDI.MIDINoteAttribute.init(rawValue:UInt8)"] = String(MIDINoteAttribute.manufacturerSpecific.rawValue as UInt8)
    значения["CoreMIDI.MIDINotificationMessageID.init(rawValue:Int32)"] = String(MIDINotificationMessageID.msgIOError.rawValue as Int32)
    значения["CoreMIDI.MIDIObjectType.init(rawValue:Int32)"] = String(MIDIObjectType.destination.rawValue as Int32)
    значения["CoreMIDI.MIDIPerNoteManagementOptions.init(rawValue:UInt8)"] = String(MIDIPerNoteManagementOptions.detach.rawValue as UInt8)
    значения["CoreMIDI.MIDIProgramChangeOptions.init(rawValue:UInt8)"] = String(MIDIProgramChangeOptions.bankValid.rawValue as UInt8)
    значения["CoreMIDI.MIDIProtocolID.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in MIDIProtocolID(rawValue: n)?.rawValue }
    значения["CoreMIDI.MIDISysExStatus.init(rawValue:UInt32)"] = String(MIDISysExStatus.complete.rawValue as UInt32)
    значения["CoreMIDI.MIDISystemStatus.init(rawValue:UInt32)"] = String(MIDISystemStatus.statusActiveSending.rawValue as UInt32)
    значения["CoreMIDI.MIDITransformControlType.init(rawValue:UInt8)"] = String(MIDITransformControlType.controlType_14Bit.rawValue as UInt8)
    значения["CoreMIDI.MIDITransformType.init(rawValue:UInt16)"] = String(MIDITransformType.add.rawValue as UInt16)
    значения["CoreMIDI.MIDIUMPCIObjectBackingType.init(rawValue:UInt8)"] = String(MIDIUMPCIObjectBackingType.driverDevice.rawValue as UInt8)
    значения["CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.init(rawValue:String)"] = String(MIDIUMPEndpointManager.DictionaryKey.endpointObject.rawValue as String)
    значения["CoreMIDI.MIDIUMPFunctionBlockDirection.init(rawValue:Int32)"] = String(MIDIUMPFunctionBlockDirection.bidirectional.rawValue as Int32)
    значения["CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.init(rawValue:Int32)"] = String(MIDIUMPFunctionBlockMIDI1Info.notMIDI1.rawValue as Int32)
    значения["CoreMIDI.MIDIUMPFunctionBlockUIHint.init(rawValue:Int32)"] = String(MIDIUMPFunctionBlockUIHint.receiver.rawValue as Int32)
    значения["CoreMIDI.MIDIUMPProtocolOptions.init(rawValue:MIDIUInteger4)"] = String(MIDIUMPProtocolOptions.midi1.rawValue as UInt8)
    значения["CoreMIDI.MIDIUtilityStatus.init(rawValue:UInt32)"] = String(MIDIUtilityStatus.NOOP.rawValue as UInt32)
    значения["CoreMIDI.UMPStreamMessageFormat.init(rawValue:UInt8)"] = String(UMPStreamMessageFormat.complete.rawValue as UInt8)
    значения["CoreMIDI.UMPStreamMessageStatus.init(rawValue:UInt32)"] = String(UMPStreamMessageStatus.deviceIdentityNotification.rawValue as UInt32)
}
