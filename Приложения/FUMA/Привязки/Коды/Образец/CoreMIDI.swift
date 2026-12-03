// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMIDI
import Foundation

@MainActor func примерCoreMIDI(_ числа: inout [String: String]) {
    let _: UInt8.Type = MIDIUInteger4.self
    let _: UInt8.Type = MIDIUInteger7.self
    числа["CoreMIDI.MIDICICategoryOptions.init(rawValue:MIDIUInteger7)"] = String(MIDICICategoryOptions.processInquirySupported.rawValue as UInt8)
    числа["CoreMIDI.MIDICIDeviceType.init(rawValue:UInt8)"] = String(MIDICIDeviceType.legacyMIDI1.rawValue as UInt8)
    числа["CoreMIDI.MIDICIManagementMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIManagementMessageType.discovery.rawValue as UInt8)
    числа["CoreMIDI.MIDICIProcessInquiryMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIProcessInquiryMessageType.endOfMIDIMessageReport.rawValue as UInt8)
    числа["CoreMIDI.MIDICIProfileMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIProfileMessageType.detailsInquiry.rawValue as UInt8)
    числа["CoreMIDI.MIDICIProfileType.init(rawValue:UInt8)"] = String(MIDICIProfileType.functionBlock.rawValue as UInt8)
    числа["CoreMIDI.MIDICIPropertyExchangeMessageType.init(rawValue:MIDIUInteger7)"] = String(MIDICIPropertyExchangeMessageType.inquiryGetPropertyData.rawValue as UInt8)
    числа["CoreMIDI.MIDICIPropertyExchangeRequestID.init(rawValue:UInt8)"] = подобрать { (n: UInt8) -> UInt8? in MIDICIPropertyExchangeRequestID(rawValue: n).rawValue }
    числа["CoreMIDI.MIDICVStatus.init(rawValue:UInt32)"] = String(MIDICVStatus.assignableControl.rawValue as UInt32)
    числа["CoreMIDI.MIDIMessageType.init(rawValue:UInt32)"] = String(MIDIMessageType.channelVoice1.rawValue as UInt32)
    числа["CoreMIDI.MIDINetworkConnectionPolicy.init(rawValue:UInt)"] = String(MIDINetworkConnectionPolicy.anyone.rawValue as UInt)
    числа["CoreMIDI.MIDINoteAttribute.init(rawValue:UInt8)"] = String(MIDINoteAttribute.manufacturerSpecific.rawValue as UInt8)
    числа["CoreMIDI.MIDINotificationMessageID.init(rawValue:Int32)"] = String(MIDINotificationMessageID.msgIOError.rawValue as Int32)
    числа["CoreMIDI.MIDIObjectType.init(rawValue:Int32)"] = String(MIDIObjectType.destination.rawValue as Int32)
    числа["CoreMIDI.MIDIPerNoteManagementOptions.init(rawValue:UInt8)"] = String(MIDIPerNoteManagementOptions.detach.rawValue as UInt8)
    числа["CoreMIDI.MIDIProgramChangeOptions.init(rawValue:UInt8)"] = String(MIDIProgramChangeOptions.bankValid.rawValue as UInt8)
    числа["CoreMIDI.MIDIProtocolID.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in MIDIProtocolID(rawValue: n)?.rawValue }
    числа["CoreMIDI.MIDISysExStatus.init(rawValue:UInt32)"] = String(MIDISysExStatus.complete.rawValue as UInt32)
    числа["CoreMIDI.MIDISystemStatus.init(rawValue:UInt32)"] = String(MIDISystemStatus.statusActiveSending.rawValue as UInt32)
    числа["CoreMIDI.MIDITransformControlType.init(rawValue:UInt8)"] = String(MIDITransformControlType.controlType_14Bit.rawValue as UInt8)
    числа["CoreMIDI.MIDITransformType.init(rawValue:UInt16)"] = String(MIDITransformType.add.rawValue as UInt16)
    числа["CoreMIDI.MIDIUMPCIObjectBackingType.init(rawValue:UInt8)"] = String(MIDIUMPCIObjectBackingType.driverDevice.rawValue as UInt8)
    числа["CoreMIDI.MIDIUMPFunctionBlockDirection.init(rawValue:Int32)"] = String(MIDIUMPFunctionBlockDirection.bidirectional.rawValue as Int32)
    числа["CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.init(rawValue:Int32)"] = String(MIDIUMPFunctionBlockMIDI1Info.notMIDI1.rawValue as Int32)
    числа["CoreMIDI.MIDIUMPFunctionBlockUIHint.init(rawValue:Int32)"] = String(MIDIUMPFunctionBlockUIHint.receiver.rawValue as Int32)
    числа["CoreMIDI.MIDIUMPProtocolOptions.init(rawValue:MIDIUInteger4)"] = String(MIDIUMPProtocolOptions.midi1.rawValue as UInt8)
    числа["CoreMIDI.MIDIUtilityStatus.init(rawValue:UInt32)"] = String(MIDIUtilityStatus.NOOP.rawValue as UInt32)
    числа["CoreMIDI.UMPStreamMessageFormat.init(rawValue:UInt8)"] = String(UMPStreamMessageFormat.complete.rawValue as UInt8)
    числа["CoreMIDI.UMPStreamMessageStatus.init(rawValue:UInt32)"] = String(UMPStreamMessageStatus.deviceIdentityNotification.rawValue as UInt32)
}
