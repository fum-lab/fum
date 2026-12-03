// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IOUSBHost
@MainActor func часть9261(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9264(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9267(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9270(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9273(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9276(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9279(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9282(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9285(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9288(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9291(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9294(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9297(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9300(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9303(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9306(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9309(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9312(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9315(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9318(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть9321(_ память: inout ПамятьAPI) throws {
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
