// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Virtualization
@MainActor func часть13215(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageCachingMode.automatic()", { VZDiskImageCachingMode.automatic } as @Sendable () -> VZDiskImageCachingMode)
    } else {
        try обработать("Virtualization.VZDiskImageCachingMode.automatic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageCachingMode.rawValue(VZDiskImageCachingMode)", { $0.rawValue } as @Sendable (VZDiskImageCachingMode) -> Int)
    } else {
        try обработать("Virtualization.VZDiskImageCachingMode.rawValue(VZDiskImageCachingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13218(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageCachingMode.init(rawValue:Int)", { VZDiskImageCachingMode(rawValue: $0) } as @Sendable (Int) -> VZDiskImageCachingMode?)
    } else {
        try обработать("Virtualization.VZDiskImageCachingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageCachingMode.rawValue(VZDiskImageCachingMode)", { $0.rawValue } as @Sendable (VZDiskImageCachingMode) -> Int)
    } else {
        try обработать("Virtualization.VZDiskImageCachingMode.rawValue(VZDiskImageCachingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13221(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageSynchronizationMode.fsync()", { VZDiskImageSynchronizationMode.fsync } as @Sendable () -> VZDiskImageSynchronizationMode)
    } else {
        try обработать("Virtualization.VZDiskImageSynchronizationMode.fsync()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageSynchronizationMode.rawValue(VZDiskImageSynchronizationMode)", { $0.rawValue } as @Sendable (VZDiskImageSynchronizationMode) -> Int)
    } else {
        try обработать("Virtualization.VZDiskImageSynchronizationMode.rawValue(VZDiskImageSynchronizationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13224(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageSynchronizationMode.init(rawValue:Int)", { VZDiskImageSynchronizationMode(rawValue: $0) } as @Sendable (Int) -> VZDiskImageSynchronizationMode?)
    } else {
        try обработать("Virtualization.VZDiskImageSynchronizationMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskImageSynchronizationMode.rawValue(VZDiskImageSynchronizationMode)", { $0.rawValue } as @Sendable (VZDiskImageSynchronizationMode) -> Int)
    } else {
        try обработать("Virtualization.VZDiskImageSynchronizationMode.rawValue(VZDiskImageSynchronizationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13227(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskSynchronizationMode.full()", { VZDiskSynchronizationMode.full } as @Sendable () -> VZDiskSynchronizationMode)
    } else {
        try обработать("Virtualization.VZDiskSynchronizationMode.full()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskSynchronizationMode.rawValue(VZDiskSynchronizationMode)", { $0.rawValue } as @Sendable (VZDiskSynchronizationMode) -> Int)
    } else {
        try обработать("Virtualization.VZDiskSynchronizationMode.rawValue(VZDiskSynchronizationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13230(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskSynchronizationMode.init(rawValue:Int)", { VZDiskSynchronizationMode(rawValue: $0) } as @Sendable (Int) -> VZDiskSynchronizationMode?)
    } else {
        try обработать("Virtualization.VZDiskSynchronizationMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZDiskSynchronizationMode.rawValue(VZDiskSynchronizationMode)", { $0.rawValue } as @Sendable (VZDiskSynchronizationMode) -> Int)
    } else {
        try обработать("Virtualization.VZDiskSynchronizationMode.rawValue(VZDiskSynchronizationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13233(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZEFIVariableStore.InitializationOptions.allowOverwrite()", { VZEFIVariableStore.InitializationOptions.allowOverwrite } as @Sendable () -> VZEFIVariableStore.InitializationOptions)
    } else {
        try обработать("Virtualization.VZEFIVariableStore.InitializationOptions.allowOverwrite()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZEFIVariableStore.InitializationOptions.rawValue(VZEFIVariableStore.InitializationOptions)", { $0.rawValue } as @Sendable (VZEFIVariableStore.InitializationOptions) -> UInt)
    } else {
        try обработать("Virtualization.VZEFIVariableStore.InitializationOptions.rawValue(VZEFIVariableStore.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13236(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZEFIVariableStore.InitializationOptions.init(rawValue:UInt)", { VZEFIVariableStore.InitializationOptions(rawValue: $0) } as @Sendable (UInt) -> VZEFIVariableStore.InitializationOptions)
    } else {
        try обработать("Virtualization.VZEFIVariableStore.InitializationOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZEFIVariableStore.InitializationOptions.rawValue(VZEFIVariableStore.InitializationOptions)", { $0.rawValue } as @Sendable (VZEFIVariableStore.InitializationOptions) -> UInt)
    } else {
        try обработать("Virtualization.VZEFIVariableStore.InitializationOptions.rawValue(VZEFIVariableStore.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13239(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZError.Code.deviceAlreadyAttached()", { VZError.Code.deviceAlreadyAttached } as @Sendable () -> VZError.Code)
    } else {
        try обработать("Virtualization.VZError.Code.deviceAlreadyAttached()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZError.Code.rawValue(VZError.Code)", { $0.rawValue } as @Sendable (VZError.Code) -> Int)
    } else {
        try обработать("Virtualization.VZError.Code.rawValue(VZError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13242(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZError.Code.init(rawValue:Int)", { VZError.Code(rawValue: $0) } as @Sendable (Int) -> VZError.Code?)
    } else {
        try обработать("Virtualization.VZError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZError.Code.rawValue(VZError.Code)", { $0.rawValue } as @Sendable (VZError.Code) -> Int)
    } else {
        try обработать("Virtualization.VZError.Code.rawValue(VZError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13245(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZLinuxRosettaAvailability.installed()", { VZLinuxRosettaAvailability.installed } as @Sendable () -> VZLinuxRosettaAvailability)
    } else {
        try обработать("Virtualization.VZLinuxRosettaAvailability.installed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZLinuxRosettaAvailability.rawValue(VZLinuxRosettaAvailability)", { $0.rawValue } as @Sendable (VZLinuxRosettaAvailability) -> Int)
    } else {
        try обработать("Virtualization.VZLinuxRosettaAvailability.rawValue(VZLinuxRosettaAvailability)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZLinuxRosettaAvailability.init(rawValue:Int)", { VZLinuxRosettaAvailability(rawValue: $0) } as @Sendable (Int) -> VZLinuxRosettaAvailability?)
    } else {
        try обработать("Virtualization.VZLinuxRosettaAvailability.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZLinuxRosettaAvailability.rawValue(VZLinuxRosettaAvailability)", { $0.rawValue } as @Sendable (VZLinuxRosettaAvailability) -> Int)
    } else {
        try обработать("Virtualization.VZLinuxRosettaAvailability.rawValue(VZLinuxRosettaAvailability)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13251(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZMacAuxiliaryStorage.InitializationOptions.allowOverwrite()", { VZMacAuxiliaryStorage.InitializationOptions.allowOverwrite } as @Sendable () -> VZMacAuxiliaryStorage.InitializationOptions)
    } else {
        try обработать("Virtualization.VZMacAuxiliaryStorage.InitializationOptions.allowOverwrite()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZMacAuxiliaryStorage.InitializationOptions.rawValue(VZMacAuxiliaryStorage.InitializationOptions)", { $0.rawValue } as @Sendable (VZMacAuxiliaryStorage.InitializationOptions) -> UInt)
    } else {
        try обработать("Virtualization.VZMacAuxiliaryStorage.InitializationOptions.rawValue(VZMacAuxiliaryStorage.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13254(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZMacAuxiliaryStorage.InitializationOptions.init(rawValue:UInt)", { VZMacAuxiliaryStorage.InitializationOptions(rawValue: $0) } as @Sendable (UInt) -> VZMacAuxiliaryStorage.InitializationOptions)
    } else {
        try обработать("Virtualization.VZMacAuxiliaryStorage.InitializationOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZMacAuxiliaryStorage.InitializationOptions.rawValue(VZMacAuxiliaryStorage.InitializationOptions)", { $0.rawValue } as @Sendable (VZMacAuxiliaryStorage.InitializationOptions) -> UInt)
    } else {
        try обработать("Virtualization.VZMacAuxiliaryStorage.InitializationOptions.rawValue(VZMacAuxiliaryStorage.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13257(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZVirtualMachine.State.error()", { VZVirtualMachine.State.error } as @Sendable () -> VZVirtualMachine.State)
    } else {
        try обработать("Virtualization.VZVirtualMachine.State.error()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZVirtualMachine.State.rawValue(VZVirtualMachine.State)", { $0.rawValue } as @Sendable (VZVirtualMachine.State) -> Int)
    } else {
        try обработать("Virtualization.VZVirtualMachine.State.rawValue(VZVirtualMachine.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13260(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZVirtualMachine.State.init(rawValue:Int)", { VZVirtualMachine.State(rawValue: $0) } as @Sendable (Int) -> VZVirtualMachine.State?)
    } else {
        try обработать("Virtualization.VZVirtualMachine.State.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Virtualization.VZVirtualMachine.State.rawValue(VZVirtualMachine.State)", { $0.rawValue } as @Sendable (VZVirtualMachine.State) -> Int)
    } else {
        try обработать("Virtualization.VZVirtualMachine.State.rawValue(VZVirtualMachine.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
