// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Virtualization

@MainActor func примерVirtualization(_ числа: inout [String: String]) {
    числа["Virtualization.VZDiskImageCachingMode.init(rawValue:Int)"] = String(VZDiskImageCachingMode.automatic.rawValue as Int)
    числа["Virtualization.VZDiskImageSynchronizationMode.init(rawValue:Int)"] = String(VZDiskImageSynchronizationMode.fsync.rawValue as Int)
    числа["Virtualization.VZDiskSynchronizationMode.init(rawValue:Int)"] = String(VZDiskSynchronizationMode.full.rawValue as Int)
    числа["Virtualization.VZEFIVariableStore.InitializationOptions.init(rawValue:UInt)"] = String(VZEFIVariableStore.InitializationOptions.allowOverwrite.rawValue as UInt)
    числа["Virtualization.VZError.Code.init(rawValue:Int)"] = String(VZError.Code.deviceAlreadyAttached.rawValue as Int)
    числа["Virtualization.VZLinuxRosettaAvailability.init(rawValue:Int)"] = String(VZLinuxRosettaAvailability.installed.rawValue as Int)
    числа["Virtualization.VZMacAuxiliaryStorage.InitializationOptions.init(rawValue:UInt)"] = String(VZMacAuxiliaryStorage.InitializationOptions.allowOverwrite.rawValue as UInt)
    числа["Virtualization.VZVirtualMachine.State.init(rawValue:Int)"] = String(VZVirtualMachine.State.error.rawValue as Int)
}
