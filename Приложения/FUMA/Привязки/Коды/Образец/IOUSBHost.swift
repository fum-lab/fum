// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOUSBHost

@MainActor func примерIOUSBHost(_ числа: inout [String: String]) {
    числа["IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)"] = String(IOUSBHostAbortOption.asynchronous.rawValue as UInt)
    числа["IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)"] = String(IOUSBHostIsochronousTransactionOptions.wrap.rawValue as UInt32)
    числа["IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IOUSBHostIsochronousTransferOptions(rawValue: n).rawValue }
    числа["IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectDataOptions.kernelUserShared.rawValue as UInt)
    числа["IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectDestroyOptions.deviceSurrender.rawValue as UInt)
    числа["IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)"] = String(IOUSBHostObjectInitOptions.deviceCapture.rawValue as UInt)
}
