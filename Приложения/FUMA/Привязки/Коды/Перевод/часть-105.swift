// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IOUSBHost
@MainActor func часть10785(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.asynchronous()", { IOUSBHostAbortOption.asynchronous } as @Sendable () -> IOUSBHostAbortOption)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.asynchronous()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)", { $0.rawValue } as @Sendable (IOUSBHostAbortOption) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10788(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)", { IOUSBHostAbortOption(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostAbortOption?)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)", { $0.rawValue } as @Sendable (IOUSBHostAbortOption) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10791(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIControllerState.init(rawValue:UInt32)", { IOUSBHostCIControllerState(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIControllerState)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIControllerState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIControllerState.rawValue(IOUSBHostCIControllerState)", { $0.rawValue } as @Sendable (IOUSBHostCIControllerState) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIControllerState.rawValue(IOUSBHostCIControllerState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10794(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIDeviceSpeed.init(rawValue:UInt32)", { IOUSBHostCIDeviceSpeed(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIDeviceSpeed)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIDeviceSpeed.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIDeviceSpeed.rawValue(IOUSBHostCIDeviceSpeed)", { $0.rawValue } as @Sendable (IOUSBHostCIDeviceSpeed) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIDeviceSpeed.rawValue(IOUSBHostCIDeviceSpeed)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10797(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIDeviceState.init(rawValue:UInt32)", { IOUSBHostCIDeviceState(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIDeviceState)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIDeviceState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIDeviceState.rawValue(IOUSBHostCIDeviceState)", { $0.rawValue } as @Sendable (IOUSBHostCIDeviceState) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIDeviceState.rawValue(IOUSBHostCIDeviceState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10800(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIEndpointState.init(rawValue:UInt32)", { IOUSBHostCIEndpointState(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIEndpointState)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIEndpointState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIEndpointState.rawValue(IOUSBHostCIEndpointState)", { $0.rawValue } as @Sendable (IOUSBHostCIEndpointState) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIEndpointState.rawValue(IOUSBHostCIEndpointState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10803(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIExceptionType.init(rawValue:UInt32)", { IOUSBHostCIExceptionType(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIExceptionType)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIExceptionType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIExceptionType.rawValue(IOUSBHostCIExceptionType)", { $0.rawValue } as @Sendable (IOUSBHostCIExceptionType) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIExceptionType.rawValue(IOUSBHostCIExceptionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10806(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCILinkState.init(rawValue:UInt32)", { IOUSBHostCILinkState(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCILinkState)
    } else {
        try обработать("IOUSBHost.IOUSBHostCILinkState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCILinkState.rawValue(IOUSBHostCILinkState)", { $0.rawValue } as @Sendable (IOUSBHostCILinkState) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCILinkState.rawValue(IOUSBHostCILinkState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10809(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIMessageStatus.init(rawValue:UInt32)", { IOUSBHostCIMessageStatus(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIMessageStatus)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIMessageStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIMessageStatus.rawValue(IOUSBHostCIMessageStatus)", { $0.rawValue } as @Sendable (IOUSBHostCIMessageStatus) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIMessageStatus.rawValue(IOUSBHostCIMessageStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10812(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIMessageType.init(rawValue:UInt32)", { IOUSBHostCIMessageType(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIMessageType)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIMessageType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIMessageType.rawValue(IOUSBHostCIMessageType)", { $0.rawValue } as @Sendable (IOUSBHostCIMessageType) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIMessageType.rawValue(IOUSBHostCIMessageType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10815(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIPortState.init(rawValue:UInt32)", { IOUSBHostCIPortState(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIPortState)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIPortState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIPortState.rawValue(IOUSBHostCIPortState)", { $0.rawValue } as @Sendable (IOUSBHostCIPortState) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIPortState.rawValue(IOUSBHostCIPortState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10818(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIUserClientVersion.init(rawValue:UInt32)", { IOUSBHostCIUserClientVersion(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostCIUserClientVersion)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIUserClientVersion.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostCIUserClientVersion.rawValue(IOUSBHostCIUserClientVersion)", { $0.rawValue } as @Sendable (IOUSBHostCIUserClientVersion) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostCIUserClientVersion.rawValue(IOUSBHostCIUserClientVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10821(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostDevicePropertyKey.containerID()", { IOUSBHostDevicePropertyKey.containerID } as @Sendable () -> IOUSBHostDevicePropertyKey)
    } else {
        try обработать("IOUSBHost.IOUSBHostDevicePropertyKey.containerID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostDevicePropertyKey.rawValue(IOUSBHostDevicePropertyKey)", { $0.rawValue } as @Sendable (IOUSBHostDevicePropertyKey) -> String)
    } else {
        try обработать("IOUSBHost.IOUSBHostDevicePropertyKey.rawValue(IOUSBHostDevicePropertyKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10824(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostDevicePropertyKey.init(rawValue:String)", { IOUSBHostDevicePropertyKey(rawValue: $0) } as @Sendable (String) -> IOUSBHostDevicePropertyKey)
    } else {
        try обработать("IOUSBHost.IOUSBHostDevicePropertyKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostDevicePropertyKey.rawValue(IOUSBHostDevicePropertyKey)", { $0.rawValue } as @Sendable (IOUSBHostDevicePropertyKey) -> String)
    } else {
        try обработать("IOUSBHost.IOUSBHostDevicePropertyKey.rawValue(IOUSBHostDevicePropertyKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10827(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostInterfacePropertyKey.alternateSetting()", { IOUSBHostInterfacePropertyKey.alternateSetting } as @Sendable () -> IOUSBHostInterfacePropertyKey)
    } else {
        try обработать("IOUSBHost.IOUSBHostInterfacePropertyKey.alternateSetting()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostInterfacePropertyKey.rawValue(IOUSBHostInterfacePropertyKey)", { $0.rawValue } as @Sendable (IOUSBHostInterfacePropertyKey) -> String)
    } else {
        try обработать("IOUSBHost.IOUSBHostInterfacePropertyKey.rawValue(IOUSBHostInterfacePropertyKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10830(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostInterfacePropertyKey.init(rawValue:String)", { IOUSBHostInterfacePropertyKey(rawValue: $0) } as @Sendable (String) -> IOUSBHostInterfacePropertyKey)
    } else {
        try обработать("IOUSBHost.IOUSBHostInterfacePropertyKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostInterfacePropertyKey.rawValue(IOUSBHostInterfacePropertyKey)", { $0.rawValue } as @Sendable (IOUSBHostInterfacePropertyKey) -> String)
    } else {
        try обработать("IOUSBHost.IOUSBHostInterfacePropertyKey.rawValue(IOUSBHostInterfacePropertyKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10833(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.wrap()", { IOUSBHostIsochronousTransactionOptions.wrap } as @Sendable () -> IOUSBHostIsochronousTransactionOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.wrap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransactionOptions) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10836(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)", { IOUSBHostIsochronousTransactionOptions(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostIsochronousTransactionOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransactionOptions) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10839(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)", { IOUSBHostIsochronousTransferOptions(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostIsochronousTransferOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransferOptions.rawValue(IOUSBHostIsochronousTransferOptions)", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransferOptions) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransferOptions.rawValue(IOUSBHostIsochronousTransferOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10842(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostMatchingPropertyKey.configurationValue()", { IOUSBHostMatchingPropertyKey.configurationValue } as @Sendable () -> IOUSBHostMatchingPropertyKey)
    } else {
        try обработать("IOUSBHost.IOUSBHostMatchingPropertyKey.configurationValue()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostMatchingPropertyKey.rawValue(IOUSBHostMatchingPropertyKey)", { $0.rawValue } as @Sendable (IOUSBHostMatchingPropertyKey) -> String)
    } else {
        try обработать("IOUSBHost.IOUSBHostMatchingPropertyKey.rawValue(IOUSBHostMatchingPropertyKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10845(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostMatchingPropertyKey.init(rawValue:String)", { IOUSBHostMatchingPropertyKey(rawValue: $0) } as @Sendable (String) -> IOUSBHostMatchingPropertyKey)
    } else {
        try обработать("IOUSBHost.IOUSBHostMatchingPropertyKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostMatchingPropertyKey.rawValue(IOUSBHostMatchingPropertyKey)", { $0.rawValue } as @Sendable (IOUSBHostMatchingPropertyKey) -> String)
    } else {
        try обработать("IOUSBHost.IOUSBHostMatchingPropertyKey.rawValue(IOUSBHostMatchingPropertyKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10848(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.kernelUserShared()", { IOUSBHostObjectDataOptions.kernelUserShared } as @Sendable () -> IOUSBHostObjectDataOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.kernelUserShared()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDataOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10851(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)", { IOUSBHostObjectDataOptions(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostObjectDataOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDataOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10854(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.deviceSurrender()", { IOUSBHostObjectDestroyOptions.deviceSurrender } as @Sendable () -> IOUSBHostObjectDestroyOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.deviceSurrender()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDestroyOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10857(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)", { IOUSBHostObjectDestroyOptions(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostObjectDestroyOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDestroyOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10860(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.deviceCapture()", { IOUSBHostObjectInitOptions.deviceCapture } as @Sendable () -> IOUSBHostObjectInitOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.deviceCapture()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectInitOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10863(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)", { IOUSBHostObjectInitOptions(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostObjectInitOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectInitOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
