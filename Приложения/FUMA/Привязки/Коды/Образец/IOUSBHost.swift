// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOUSBHost

@MainActor func примерIOUSBHost(_ числа: inout [String: String]) {
    числа["IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)"] = String(IOUSBHostAbortOption.asynchronous.rawValue as UInt)
    числа["IOUSBHost.IOUSBHostCIControllerState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIControllerState(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIDeviceSpeed.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIDeviceSpeed(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIDeviceState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIDeviceState(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIEndpointState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIEndpointState(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIExceptionType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIExceptionType(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCILinkState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCILinkState(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIMessageStatus.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIMessageStatus(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIMessageType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIMessageType(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIPortState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIPortState(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostCIUserClientVersion.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostCIUserClientVersion(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)"] = String(IOUSBHostIsochronousTransactionOptions.wrap.rawValue as UInt32)
    числа["IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostIsochronousTransferOptions(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectDataOptions.kernelUserShared.rawValue as UInt)
    числа["IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectDestroyOptions.deviceSurrender.rawValue as UInt)
    числа["IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectInitOptions.deviceCapture.rawValue as UInt)
}
