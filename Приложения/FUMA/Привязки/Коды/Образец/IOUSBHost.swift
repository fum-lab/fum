// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOUSBHost

@MainActor func примерIOUSBHost(_ значения: inout [String: String]) {
    значения["IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)"] = String(IOUSBHostAbortOption.asynchronous.rawValue as UInt)
    значения["IOUSBHost.IOUSBHostCIControllerState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIControllerState(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIDeviceSpeed.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIDeviceSpeed(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIDeviceState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIDeviceState(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIEndpointState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIEndpointState(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIExceptionType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIExceptionType(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCILinkState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCILinkState(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIMessageStatus.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIMessageStatus(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIMessageType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIMessageType(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIPortState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIPortState(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostCIUserClientVersion.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIUserClientVersion(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostDevicePropertyKey.init(rawValue:String)"] = String(IOUSBHostDevicePropertyKey.containerID.rawValue as String)
    значения["IOUSBHost.IOUSBHostInterfacePropertyKey.init(rawValue:String)"] = String(IOUSBHostInterfacePropertyKey.alternateSetting.rawValue as String)
    значения["IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)"] = String(IOUSBHostIsochronousTransactionOptions.wrap.rawValue as UInt32)
    значения["IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostIsochronousTransferOptions(rawValue: n).rawValue }
    значения["IOUSBHost.IOUSBHostMatchingPropertyKey.init(rawValue:String)"] = String(IOUSBHostMatchingPropertyKey.configurationValue.rawValue as String)
    значения["IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectDataOptions.kernelUserShared.rawValue as UInt)
    значения["IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectDestroyOptions.deviceSurrender.rawValue as UInt)
    значения["IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectInitOptions.deviceCapture.rawValue as UInt)
}
