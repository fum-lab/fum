// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreMIDI
import Foundation
@MainActor func часть6273(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICICategoryOptions.processInquirySupported()", { MIDICICategoryOptions.processInquirySupported } as @Sendable () -> MIDICICategoryOptions)
    } else {
        try обработать("CoreMIDI.MIDICICategoryOptions.processInquirySupported()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICICategoryOptions.rawValue(MIDICICategoryOptions)", { $0.rawValue } as @Sendable (MIDICICategoryOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICICategoryOptions.rawValue(MIDICICategoryOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6276(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICICategoryOptions.init(rawValue:MIDIUInteger7)", { MIDICICategoryOptions(rawValue: $0) } as @Sendable (MIDIUInteger7) -> MIDICICategoryOptions)
    } else {
        try обработать("CoreMIDI.MIDICICategoryOptions.init(rawValue:MIDIUInteger7)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICICategoryOptions.rawValue(MIDICICategoryOptions)", { $0.rawValue } as @Sendable (MIDICICategoryOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICICategoryOptions.rawValue(MIDICICategoryOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6279(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceManager.DictionaryKey.deviceObject()", { MIDICIDeviceManager.DictionaryKey.deviceObject } as @Sendable () -> MIDICIDeviceManager.DictionaryKey)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceManager.DictionaryKey.deviceObject()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceManager.DictionaryKey.rawValue(MIDICIDeviceManager.DictionaryKey)", { $0.rawValue } as @Sendable (MIDICIDeviceManager.DictionaryKey) -> String)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceManager.DictionaryKey.rawValue(MIDICIDeviceManager.DictionaryKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6282(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceManager.DictionaryKey.init(rawValue:String)", { MIDICIDeviceManager.DictionaryKey(rawValue: $0) } as @Sendable (String) -> MIDICIDeviceManager.DictionaryKey)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceManager.DictionaryKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIDeviceManager.DictionaryKey.rawValue(MIDICIDeviceManager.DictionaryKey)", { $0.rawValue } as @Sendable (MIDICIDeviceManager.DictionaryKey) -> String)
    } else {
        try обработать("CoreMIDI.MIDICIDeviceManager.DictionaryKey.rawValue(MIDICIDeviceManager.DictionaryKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6285(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6288(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6291(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIManagementMessageType.discovery()", { MIDICIManagementMessageType.discovery } as @Sendable () -> MIDICIManagementMessageType)
    } else {
        try обработать("CoreMIDI.MIDICIManagementMessageType.discovery()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIManagementMessageType.rawValue(MIDICIManagementMessageType)", { $0.rawValue } as @Sendable (MIDICIManagementMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIManagementMessageType.rawValue(MIDICIManagementMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6294(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIManagementMessageType.init(rawValue:MIDIUInteger7)", { MIDICIManagementMessageType(rawValue: $0) } as @Sendable (MIDIUInteger7) -> MIDICIManagementMessageType?)
    } else {
        try обработать("CoreMIDI.MIDICIManagementMessageType.init(rawValue:MIDIUInteger7)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIManagementMessageType.rawValue(MIDICIManagementMessageType)", { $0.rawValue } as @Sendable (MIDICIManagementMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIManagementMessageType.rawValue(MIDICIManagementMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6297(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProcessInquiryMessageType.endOfMIDIMessageReport()", { MIDICIProcessInquiryMessageType.endOfMIDIMessageReport } as @Sendable () -> MIDICIProcessInquiryMessageType)
    } else {
        try обработать("CoreMIDI.MIDICIProcessInquiryMessageType.endOfMIDIMessageReport()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProcessInquiryMessageType.rawValue(MIDICIProcessInquiryMessageType)", { $0.rawValue } as @Sendable (MIDICIProcessInquiryMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIProcessInquiryMessageType.rawValue(MIDICIProcessInquiryMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6300(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProcessInquiryMessageType.init(rawValue:MIDIUInteger7)", { MIDICIProcessInquiryMessageType(rawValue: $0) } as @Sendable (MIDIUInteger7) -> MIDICIProcessInquiryMessageType?)
    } else {
        try обработать("CoreMIDI.MIDICIProcessInquiryMessageType.init(rawValue:MIDIUInteger7)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProcessInquiryMessageType.rawValue(MIDICIProcessInquiryMessageType)", { $0.rawValue } as @Sendable (MIDICIProcessInquiryMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIProcessInquiryMessageType.rawValue(MIDICIProcessInquiryMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6303(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileMessageType.detailsInquiry()", { MIDICIProfileMessageType.detailsInquiry } as @Sendable () -> MIDICIProfileMessageType)
    } else {
        try обработать("CoreMIDI.MIDICIProfileMessageType.detailsInquiry()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileMessageType.rawValue(MIDICIProfileMessageType)", { $0.rawValue } as @Sendable (MIDICIProfileMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIProfileMessageType.rawValue(MIDICIProfileMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6306(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileMessageType.init(rawValue:MIDIUInteger7)", { MIDICIProfileMessageType(rawValue: $0) } as @Sendable (MIDIUInteger7) -> MIDICIProfileMessageType?)
    } else {
        try обработать("CoreMIDI.MIDICIProfileMessageType.init(rawValue:MIDIUInteger7)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIProfileMessageType.rawValue(MIDICIProfileMessageType)", { $0.rawValue } as @Sendable (MIDICIProfileMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIProfileMessageType.rawValue(MIDICIProfileMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6309(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6312(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6315(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIPropertyExchangeMessageType.inquiryGetPropertyData()", { MIDICIPropertyExchangeMessageType.inquiryGetPropertyData } as @Sendable () -> MIDICIPropertyExchangeMessageType)
    } else {
        try обработать("CoreMIDI.MIDICIPropertyExchangeMessageType.inquiryGetPropertyData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIPropertyExchangeMessageType.rawValue(MIDICIPropertyExchangeMessageType)", { $0.rawValue } as @Sendable (MIDICIPropertyExchangeMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIPropertyExchangeMessageType.rawValue(MIDICIPropertyExchangeMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6318(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIPropertyExchangeMessageType.init(rawValue:MIDIUInteger7)", { MIDICIPropertyExchangeMessageType(rawValue: $0) } as @Sendable (MIDIUInteger7) -> MIDICIPropertyExchangeMessageType?)
    } else {
        try обработать("CoreMIDI.MIDICIPropertyExchangeMessageType.init(rawValue:MIDIUInteger7)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDICIPropertyExchangeMessageType.rawValue(MIDICIPropertyExchangeMessageType)", { $0.rawValue } as @Sendable (MIDICIPropertyExchangeMessageType) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDICIPropertyExchangeMessageType.rawValue(MIDICIPropertyExchangeMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6321(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6324(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6327(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6330(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6333(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6336(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6339(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6342(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6345(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6348(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6351(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6354(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6357(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6360(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6363(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6366(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6369(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6372(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6375(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6378(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6381(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6384(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6387(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6390(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6393(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6396(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6399(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6402(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6405(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.endpointObject()", { MIDIUMPEndpointManager.DictionaryKey.endpointObject } as @Sendable () -> MIDIUMPEndpointManager.DictionaryKey)
    } else {
        try обработать("CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.endpointObject()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.rawValue(MIDIUMPEndpointManager.DictionaryKey)", { $0.rawValue } as @Sendable (MIDIUMPEndpointManager.DictionaryKey) -> String)
    } else {
        try обработать("CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.rawValue(MIDIUMPEndpointManager.DictionaryKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6408(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.init(rawValue:String)", { MIDIUMPEndpointManager.DictionaryKey(rawValue: $0) } as @Sendable (String) -> MIDIUMPEndpointManager.DictionaryKey)
    } else {
        try обработать("CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.rawValue(MIDIUMPEndpointManager.DictionaryKey)", { $0.rawValue } as @Sendable (MIDIUMPEndpointManager.DictionaryKey) -> String)
    } else {
        try обработать("CoreMIDI.MIDIUMPEndpointManager.DictionaryKey.rawValue(MIDIUMPEndpointManager.DictionaryKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6411(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6414(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6417(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6420(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6423(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6426(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6429(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPProtocolOptions.midi1()", { MIDIUMPProtocolOptions.midi1 } as @Sendable () -> MIDIUMPProtocolOptions)
    } else {
        try обработать("CoreMIDI.MIDIUMPProtocolOptions.midi1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPProtocolOptions.rawValue(MIDIUMPProtocolOptions)", { $0.rawValue } as @Sendable (MIDIUMPProtocolOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIUMPProtocolOptions.rawValue(MIDIUMPProtocolOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPProtocolOptions.init(rawValue:MIDIUInteger4)", { MIDIUMPProtocolOptions(rawValue: $0) } as @Sendable (MIDIUInteger4) -> MIDIUMPProtocolOptions)
    } else {
        try обработать("CoreMIDI.MIDIUMPProtocolOptions.init(rawValue:MIDIUInteger4)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMIDI.MIDIUMPProtocolOptions.rawValue(MIDIUMPProtocolOptions)", { $0.rawValue } as @Sendable (MIDIUMPProtocolOptions) -> UInt8)
    } else {
        try обработать("CoreMIDI.MIDIUMPProtocolOptions.rawValue(MIDIUMPProtocolOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6435(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6438(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6441(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6444(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6447(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6450(_ память: inout ПамятьAPI) throws {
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
