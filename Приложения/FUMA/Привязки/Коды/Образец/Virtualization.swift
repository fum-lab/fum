// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Virtualization

@MainActor func примерVirtualization(_ значения: inout [String: String]) {
    значения["Virtualization.VZDiskImageCachingMode.init(rawValue:Int)"] = String(VZDiskImageCachingMode.automatic.rawValue as Int)
    значения["Virtualization.VZDiskImageSynchronizationMode.init(rawValue:Int)"] = String(VZDiskImageSynchronizationMode.fsync.rawValue as Int)
    значения["Virtualization.VZDiskSynchronizationMode.init(rawValue:Int)"] = String(VZDiskSynchronizationMode.full.rawValue as Int)
    значения["Virtualization.VZEFIVariableStore.InitializationOptions.init(rawValue:UInt)"] = String(VZEFIVariableStore.InitializationOptions.allowOverwrite.rawValue as UInt)
    значения["Virtualization.VZError.Code.init(rawValue:Int)"] = String(VZError.Code.deviceAlreadyAttached.rawValue as Int)
    значения["Virtualization.VZLinuxRosettaAvailability.init(rawValue:Int)"] = String(VZLinuxRosettaAvailability.installed.rawValue as Int)
    значения["Virtualization.VZMacAuxiliaryStorage.InitializationOptions.init(rawValue:UInt)"] = String(VZMacAuxiliaryStorage.InitializationOptions.allowOverwrite.rawValue as UInt)
    значения["Virtualization.VZVirtualMachine.State.init(rawValue:Int)"] = String(VZVirtualMachine.State.error.rawValue as Int)
}
