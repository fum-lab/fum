// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreMIDI
import Foundation
@MainActor func часть4203(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceType.legacyMIDI1()", { MIDICIDeviceType.legacyMIDI1 } as @Sendable () -> MIDICIDeviceType)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceType.legacyMIDI1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceType.rawValue(MIDICIDeviceType)", { $0.rawValue } as @Sendable (MIDICIDeviceType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceType.rawValue(MIDICIDeviceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4206(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceType.init(rawValue:UInt8)", { MIDICIDeviceType(rawValue: $0) } as @Sendable (UInt8) -> MIDICIDeviceType?)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceType.rawValue(MIDICIDeviceType)", { $0.rawValue } as @Sendable (MIDICIDeviceType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceType.rawValue(MIDICIDeviceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4209(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileType.functionBlock()", { MIDICIProfileType.functionBlock } as @Sendable () -> MIDICIProfileType)
    } else {
        try обработать("CoreMIDI.MIDICIProfileType.functionBlock()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileType.rawValue(MIDICIProfileType)", { $0.rawValue } as @Sendable (MIDICIProfileType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIProfileType.rawValue(MIDICIProfileType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4212(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileType.init(rawValue:UInt8)", { MIDICIProfileType(rawValue: $0) } as @Sendable (UInt8) -> MIDICIProfileType?)
    } else {
        try обработать("CoreMIDI.MIDICIProfileType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileType.rawValue(MIDICIProfileType)", { $0.rawValue } as @Sendable (MIDICIProfileType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIProfileType.rawValue(MIDICIProfileType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4215(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIPropertyExchangeRequestID.init(rawValue:UInt8)", { MIDICIPropertyExchangeRequestID(rawValue: $0) } as @Sendable (UInt8) -> MIDICIPropertyExchangeRequestID)
    } else {
        try обработать("CoreMIDI.MIDICIPropertyExchangeRequestID.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIPropertyExchangeRequestID.rawValue(MIDICIPropertyExchangeRequestID)", { $0.rawValue } as @Sendable (MIDICIPropertyExchangeRequestID) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIPropertyExchangeRequestID.rawValue(MIDICIPropertyExchangeRequestID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4218(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICVStatus.assignableControl()", { MIDICVStatus.assignableControl } as @Sendable () -> MIDICVStatus)
    } else {
        try обработать("CoreMIDI.MIDICVStatus.assignableControl()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICVStatus.rawValue(MIDICVStatus)", { $0.rawValue } as @Sendable (MIDICVStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDICVStatus.rawValue(MIDICVStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4221(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICVStatus.init(rawValue:UInt32)", { MIDICVStatus(rawValue: $0) } as @Sendable (UInt32) -> MIDICVStatus?)
    } else {
        try обработать("CoreMIDI.MIDICVStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICVStatus.rawValue(MIDICVStatus)", { $0.rawValue } as @Sendable (MIDICVStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDICVStatus.rawValue(MIDICVStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4224(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIMessageType.channelVoice1()", { MIDIMessageType.channelVoice1 } as @Sendable () -> MIDIMessageType)
    } else {
        try обработать("CoreMIDI.MIDIMessageType.channelVoice1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIMessageType.rawValue(MIDIMessageType)", { $0.rawValue } as @Sendable (MIDIMessageType) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDIMessageType.rawValue(MIDIMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4227(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIMessageType.init(rawValue:UInt32)", { MIDIMessageType(rawValue: $0) } as @Sendable (UInt32) -> MIDIMessageType?)
    } else {
        try обработать("CoreMIDI.MIDIMessageType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIMessageType.rawValue(MIDIMessageType)", { $0.rawValue } as @Sendable (MIDIMessageType) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDIMessageType.rawValue(MIDIMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4230(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINetworkConnectionPolicy.anyone()", { MIDINetworkConnectionPolicy.anyone } as @Sendable () -> MIDINetworkConnectionPolicy)
    } else {
        try обработать("CoreMIDI.MIDINetworkConnectionPolicy.anyone()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINetworkConnectionPolicy.rawValue(MIDINetworkConnectionPolicy)", { $0.rawValue } as @Sendable (MIDINetworkConnectionPolicy) -> UInt)
    } else {
        try обработать("CoreMIDI.MIDINetworkConnectionPolicy.rawValue(MIDINetworkConnectionPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4233(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINetworkConnectionPolicy.init(rawValue:UInt)", { MIDINetworkConnectionPolicy(rawValue: $0) } as @Sendable (UInt) -> MIDINetworkConnectionPolicy?)
    } else {
        try обработать("CoreMIDI.MIDINetworkConnectionPolicy.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINetworkConnectionPolicy.rawValue(MIDINetworkConnectionPolicy)", { $0.rawValue } as @Sendable (MIDINetworkConnectionPolicy) -> UInt)
    } else {
        try обработать("CoreMIDI.MIDINetworkConnectionPolicy.rawValue(MIDINetworkConnectionPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4236(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINoteAttribute.manufacturerSpecific()", { MIDINoteAttribute.manufacturerSpecific } as @Sendable () -> MIDINoteAttribute)
    } else {
        try обработать("CoreMIDI.MIDINoteAttribute.manufacturerSpecific()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINoteAttribute.rawValue(MIDINoteAttribute)", { $0.rawValue } as @Sendable (MIDINoteAttribute) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDINoteAttribute.rawValue(MIDINoteAttribute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4239(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINoteAttribute.init(rawValue:UInt8)", { MIDINoteAttribute(rawValue: $0) } as @Sendable (UInt8) -> MIDINoteAttribute?)
    } else {
        try обработать("CoreMIDI.MIDINoteAttribute.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINoteAttribute.rawValue(MIDINoteAttribute)", { $0.rawValue } as @Sendable (MIDINoteAttribute) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDINoteAttribute.rawValue(MIDINoteAttribute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4242(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINotificationMessageID.msgIOError()", { MIDINotificationMessageID.msgIOError } as @Sendable () -> MIDINotificationMessageID)
    } else {
        try обработать("CoreMIDI.MIDINotificationMessageID.msgIOError()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINotificationMessageID.rawValue(MIDINotificationMessageID)", { $0.rawValue } as @Sendable (MIDINotificationMessageID) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDINotificationMessageID.rawValue(MIDINotificationMessageID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4245(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINotificationMessageID.init(rawValue:Int32)", { MIDINotificationMessageID(rawValue: $0) } as @Sendable (Int32) -> MIDINotificationMessageID?)
    } else {
        try обработать("CoreMIDI.MIDINotificationMessageID.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDINotificationMessageID.rawValue(MIDINotificationMessageID)", { $0.rawValue } as @Sendable (MIDINotificationMessageID) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDINotificationMessageID.rawValue(MIDINotificationMessageID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIObjectType.destination()", { MIDIObjectType.destination } as @Sendable () -> MIDIObjectType)
    } else {
        try обработать("CoreMIDI.MIDIObjectType.destination()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIObjectType.rawValue(MIDIObjectType)", { $0.rawValue } as @Sendable (MIDIObjectType) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIObjectType.rawValue(MIDIObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4251(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIObjectType.init(rawValue:Int32)", { MIDIObjectType(rawValue: $0) } as @Sendable (Int32) -> MIDIObjectType?)
    } else {
        try обработать("CoreMIDI.MIDIObjectType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIObjectType.rawValue(MIDIObjectType)", { $0.rawValue } as @Sendable (MIDIObjectType) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIObjectType.rawValue(MIDIObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4254(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIPerNoteManagementOptions.detach()", { MIDIPerNoteManagementOptions.detach } as @Sendable () -> MIDIPerNoteManagementOptions)
    } else {
        try обработать("CoreMIDI.MIDIPerNoteManagementOptions.detach()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIPerNoteManagementOptions.rawValue(MIDIPerNoteManagementOptions)", { $0.rawValue } as @Sendable (MIDIPerNoteManagementOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIPerNoteManagementOptions.rawValue(MIDIPerNoteManagementOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4257(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIPerNoteManagementOptions.init(rawValue:UInt8)", { MIDIPerNoteManagementOptions(rawValue: $0) } as @Sendable (UInt8) -> MIDIPerNoteManagementOptions)
    } else {
        try обработать("CoreMIDI.MIDIPerNoteManagementOptions.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIPerNoteManagementOptions.rawValue(MIDIPerNoteManagementOptions)", { $0.rawValue } as @Sendable (MIDIPerNoteManagementOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIPerNoteManagementOptions.rawValue(MIDIPerNoteManagementOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4260(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIProgramChangeOptions.bankValid()", { MIDIProgramChangeOptions.bankValid } as @Sendable () -> MIDIProgramChangeOptions)
    } else {
        try обработать("CoreMIDI.MIDIProgramChangeOptions.bankValid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIProgramChangeOptions.rawValue(MIDIProgramChangeOptions)", { $0.rawValue } as @Sendable (MIDIProgramChangeOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIProgramChangeOptions.rawValue(MIDIProgramChangeOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4263(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIProgramChangeOptions.init(rawValue:UInt8)", { MIDIProgramChangeOptions(rawValue: $0) } as @Sendable (UInt8) -> MIDIProgramChangeOptions)
    } else {
        try обработать("CoreMIDI.MIDIProgramChangeOptions.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIProgramChangeOptions.rawValue(MIDIProgramChangeOptions)", { $0.rawValue } as @Sendable (MIDIProgramChangeOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIProgramChangeOptions.rawValue(MIDIProgramChangeOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4266(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIProtocolID.init(rawValue:Int32)", { MIDIProtocolID(rawValue: $0) } as @Sendable (Int32) -> MIDIProtocolID?)
    } else {
        try обработать("CoreMIDI.MIDIProtocolID.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIProtocolID.rawValue(MIDIProtocolID)", { $0.rawValue } as @Sendable (MIDIProtocolID) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIProtocolID.rawValue(MIDIProtocolID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4269(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISysExStatus.complete()", { MIDISysExStatus.complete } as @Sendable () -> MIDISysExStatus)
    } else {
        try обработать("CoreMIDI.MIDISysExStatus.complete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISysExStatus.rawValue(MIDISysExStatus)", { $0.rawValue } as @Sendable (MIDISysExStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDISysExStatus.rawValue(MIDISysExStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4272(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISysExStatus.init(rawValue:UInt32)", { MIDISysExStatus(rawValue: $0) } as @Sendable (UInt32) -> MIDISysExStatus?)
    } else {
        try обработать("CoreMIDI.MIDISysExStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISysExStatus.rawValue(MIDISysExStatus)", { $0.rawValue } as @Sendable (MIDISysExStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDISysExStatus.rawValue(MIDISysExStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4275(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISystemStatus.statusActiveSending()", { MIDISystemStatus.statusActiveSending } as @Sendable () -> MIDISystemStatus)
    } else {
        try обработать("CoreMIDI.MIDISystemStatus.statusActiveSending()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISystemStatus.rawValue(MIDISystemStatus)", { $0.rawValue } as @Sendable (MIDISystemStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDISystemStatus.rawValue(MIDISystemStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4278(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISystemStatus.init(rawValue:UInt32)", { MIDISystemStatus(rawValue: $0) } as @Sendable (UInt32) -> MIDISystemStatus?)
    } else {
        try обработать("CoreMIDI.MIDISystemStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDISystemStatus.rawValue(MIDISystemStatus)", { $0.rawValue } as @Sendable (MIDISystemStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDISystemStatus.rawValue(MIDISystemStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4281(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformControlType.controlType_14Bit()", { MIDITransformControlType.controlType_14Bit } as @Sendable () -> MIDITransformControlType)
    } else {
        try обработать("CoreMIDI.MIDITransformControlType.controlType_14Bit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformControlType.rawValue(MIDITransformControlType)", { $0.rawValue } as @Sendable (MIDITransformControlType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDITransformControlType.rawValue(MIDITransformControlType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4284(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformControlType.init(rawValue:UInt8)", { MIDITransformControlType(rawValue: $0) } as @Sendable (UInt8) -> MIDITransformControlType?)
    } else {
        try обработать("CoreMIDI.MIDITransformControlType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformControlType.rawValue(MIDITransformControlType)", { $0.rawValue } as @Sendable (MIDITransformControlType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDITransformControlType.rawValue(MIDITransformControlType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4287(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformType.add()", { MIDITransformType.add } as @Sendable () -> MIDITransformType)
    } else {
        try обработать("CoreMIDI.MIDITransformType.add()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformType.rawValue(MIDITransformType)", { $0.rawValue } as @Sendable (MIDITransformType) -> UInt16)
    } else {
        try обработать("CoreMIDI.MIDITransformType.rawValue(MIDITransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4290(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformType.init(rawValue:UInt16)", { MIDITransformType(rawValue: $0) } as @Sendable (UInt16) -> MIDITransformType?)
    } else {
        try обработать("CoreMIDI.MIDITransformType.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDITransformType.rawValue(MIDITransformType)", { $0.rawValue } as @Sendable (MIDITransformType) -> UInt16)
    } else {
        try обработать("CoreMIDI.MIDITransformType.rawValue(MIDITransformType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4293(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPCIObjectBackingType.driverDevice()", { MIDIUMPCIObjectBackingType.driverDevice } as @Sendable () -> MIDIUMPCIObjectBackingType)
    } else {
        try обработать("CoreMIDI.MIDIUMPCIObjectBackingType.driverDevice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPCIObjectBackingType.rawValue(MIDIUMPCIObjectBackingType)", { $0.rawValue } as @Sendable (MIDIUMPCIObjectBackingType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIUMPCIObjectBackingType.rawValue(MIDIUMPCIObjectBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4296(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPCIObjectBackingType.init(rawValue:UInt8)", { MIDIUMPCIObjectBackingType(rawValue: $0) } as @Sendable (UInt8) -> MIDIUMPCIObjectBackingType?)
    } else {
        try обработать("CoreMIDI.MIDIUMPCIObjectBackingType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPCIObjectBackingType.rawValue(MIDIUMPCIObjectBackingType)", { $0.rawValue } as @Sendable (MIDIUMPCIObjectBackingType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIUMPCIObjectBackingType.rawValue(MIDIUMPCIObjectBackingType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4299(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockDirection.bidirectional()", { MIDIUMPFunctionBlockDirection.bidirectional } as @Sendable () -> MIDIUMPFunctionBlockDirection)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockDirection.bidirectional()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockDirection.rawValue(MIDIUMPFunctionBlockDirection)", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockDirection) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockDirection.rawValue(MIDIUMPFunctionBlockDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4302(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockDirection.init(rawValue:Int32)", { MIDIUMPFunctionBlockDirection(rawValue: $0) } as @Sendable (Int32) -> MIDIUMPFunctionBlockDirection?)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockDirection.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockDirection.rawValue(MIDIUMPFunctionBlockDirection)", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockDirection) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockDirection.rawValue(MIDIUMPFunctionBlockDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4305(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.notMIDI1()", { MIDIUMPFunctionBlockMIDI1Info.notMIDI1 } as @Sendable () -> MIDIUMPFunctionBlockMIDI1Info)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.notMIDI1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.rawValue(MIDIUMPFunctionBlockMIDI1Info)", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockMIDI1Info) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.rawValue(MIDIUMPFunctionBlockMIDI1Info)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4308(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.init(rawValue:Int32)", { MIDIUMPFunctionBlockMIDI1Info(rawValue: $0) } as @Sendable (Int32) -> MIDIUMPFunctionBlockMIDI1Info?)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.rawValue(MIDIUMPFunctionBlockMIDI1Info)", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockMIDI1Info) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockMIDI1Info.rawValue(MIDIUMPFunctionBlockMIDI1Info)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4311(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockUIHint.receiver()", { MIDIUMPFunctionBlockUIHint.receiver } as @Sendable () -> MIDIUMPFunctionBlockUIHint)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockUIHint.receiver()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockUIHint.rawValue(MIDIUMPFunctionBlockUIHint)", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockUIHint) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockUIHint.rawValue(MIDIUMPFunctionBlockUIHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4314(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockUIHint.init(rawValue:Int32)", { MIDIUMPFunctionBlockUIHint(rawValue: $0) } as @Sendable (Int32) -> MIDIUMPFunctionBlockUIHint?)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockUIHint.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPFunctionBlockUIHint.rawValue(MIDIUMPFunctionBlockUIHint)", { $0.rawValue } as @Sendable (MIDIUMPFunctionBlockUIHint) -> Int32)
    } else {
        try обработать("CoreMIDI.MIDIUMPFunctionBlockUIHint.rawValue(MIDIUMPFunctionBlockUIHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4317(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUtilityStatus.NOOP()", { MIDIUtilityStatus.NOOP } as @Sendable () -> MIDIUtilityStatus)
    } else {
        try обработать("CoreMIDI.MIDIUtilityStatus.NOOP()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUtilityStatus.rawValue(MIDIUtilityStatus)", { $0.rawValue } as @Sendable (MIDIUtilityStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDIUtilityStatus.rawValue(MIDIUtilityStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4320(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUtilityStatus.init(rawValue:UInt32)", { MIDIUtilityStatus(rawValue: $0) } as @Sendable (UInt32) -> MIDIUtilityStatus?)
    } else {
        try обработать("CoreMIDI.MIDIUtilityStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUtilityStatus.rawValue(MIDIUtilityStatus)", { $0.rawValue } as @Sendable (MIDIUtilityStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.MIDIUtilityStatus.rawValue(MIDIUtilityStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4323(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageFormat.complete()", { UMPStreamMessageFormat.complete } as @Sendable () -> UMPStreamMessageFormat)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageFormat.complete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageFormat.rawValue(UMPStreamMessageFormat)", { $0.rawValue } as @Sendable (UMPStreamMessageFormat) -> UInt8)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageFormat.rawValue(UMPStreamMessageFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4326(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageFormat.init(rawValue:UInt8)", { UMPStreamMessageFormat(rawValue: $0) } as @Sendable (UInt8) -> UMPStreamMessageFormat?)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageFormat.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageFormat.rawValue(UMPStreamMessageFormat)", { $0.rawValue } as @Sendable (UMPStreamMessageFormat) -> UInt8)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageFormat.rawValue(UMPStreamMessageFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4329(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageStatus.deviceIdentityNotification()", { UMPStreamMessageStatus.deviceIdentityNotification } as @Sendable () -> UMPStreamMessageStatus)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageStatus.deviceIdentityNotification()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageStatus.rawValue(UMPStreamMessageStatus)", { $0.rawValue } as @Sendable (UMPStreamMessageStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageStatus.rawValue(UMPStreamMessageStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4332(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageStatus.init(rawValue:UInt32)", { UMPStreamMessageStatus(rawValue: $0) } as @Sendable (UInt32) -> UMPStreamMessageStatus?)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.UMPStreamMessageStatus.rawValue(UMPStreamMessageStatus)", { $0.rawValue } as @Sendable (UMPStreamMessageStatus) -> UInt32)
    } else {
        try обработать("CoreMIDI.UMPStreamMessageStatus.rawValue(UMPStreamMessageStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
