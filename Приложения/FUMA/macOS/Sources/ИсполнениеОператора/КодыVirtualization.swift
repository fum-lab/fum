// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Virtualization

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыVirtualization() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Virtualization.VZDiskImageCachingMode.rawValue(VZDiskImageCachingMode)", "Int", "{ $0.rawValue } as @Sendable (VZDiskImageCachingMode) -> Int", { $0.rawValue } as @Sendable (VZDiskImageCachingMode) -> Int)
        добавить("Virtualization.VZDiskImageSynchronizationMode.rawValue(VZDiskImageSynchronizationMode)", "Int", "{ $0.rawValue } as @Sendable (VZDiskImageSynchronizationMode) -> Int", { $0.rawValue } as @Sendable (VZDiskImageSynchronizationMode) -> Int)
        добавить("Virtualization.VZDiskSynchronizationMode.rawValue(VZDiskSynchronizationMode)", "Int", "{ $0.rawValue } as @Sendable (VZDiskSynchronizationMode) -> Int", { $0.rawValue } as @Sendable (VZDiskSynchronizationMode) -> Int)
        добавить("Virtualization.VZEFIVariableStore.InitializationOptions.rawValue(VZEFIVariableStore.InitializationOptions)", "UInt", "{ $0.rawValue } as @Sendable (VZEFIVariableStore.InitializationOptions) -> UInt", { $0.rawValue } as @Sendable (VZEFIVariableStore.InitializationOptions) -> UInt)
        добавить("Virtualization.VZError.Code.rawValue(VZError.Code)", "Int", "{ $0.rawValue } as @Sendable (VZError.Code) -> Int", { $0.rawValue } as @Sendable (VZError.Code) -> Int)
        добавить("Virtualization.VZLinuxRosettaAvailability.rawValue(VZLinuxRosettaAvailability)", "Int", "{ $0.rawValue } as @Sendable (VZLinuxRosettaAvailability) -> Int", { $0.rawValue } as @Sendable (VZLinuxRosettaAvailability) -> Int)
        добавить("Virtualization.VZMacAuxiliaryStorage.InitializationOptions.rawValue(VZMacAuxiliaryStorage.InitializationOptions)", "UInt", "{ $0.rawValue } as @Sendable (VZMacAuxiliaryStorage.InitializationOptions) -> UInt", { $0.rawValue } as @Sendable (VZMacAuxiliaryStorage.InitializationOptions) -> UInt)
        добавить("Virtualization.VZVirtualMachine.State.rawValue(VZVirtualMachine.State)", "Int", "{ $0.rawValue } as @Sendable (VZVirtualMachine.State) -> Int", { $0.rawValue } as @Sendable (VZVirtualMachine.State) -> Int)
    }
}
#endif
