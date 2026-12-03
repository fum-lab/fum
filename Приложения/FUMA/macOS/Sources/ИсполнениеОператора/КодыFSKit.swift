// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import FSKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыFSKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("FSKit.FSBlockmapFlags.rawValue(FSBlockmapFlags)", "UInt", "{ $0.rawValue } as @Sendable (FSBlockmapFlags) -> UInt", { $0.rawValue } as @Sendable (FSBlockmapFlags) -> UInt)
        добавить("FSKit.FSCompleteIOFlags.rawValue(FSCompleteIOFlags)", "UInt", "{ $0.rawValue } as @Sendable (FSCompleteIOFlags) -> UInt", { $0.rawValue } as @Sendable (FSCompleteIOFlags) -> UInt)
        добавить("FSKit.FSContainerState.rawValue(FSContainerState)", "Int", "{ $0.rawValue } as @Sendable (FSContainerState) -> Int", { $0.rawValue } as @Sendable (FSContainerState) -> Int)
        добавить("FSKit.FSDataCacheError.Code.rawValue(FSDataCacheError.Code)", "Int", "{ $0.rawValue } as @Sendable (FSDataCacheError.Code) -> Int", { $0.rawValue } as @Sendable (FSDataCacheError.Code) -> Int)
        добавить("FSKit.FSDeactivateOptions.rawValue(FSDeactivateOptions)", "Int", "{ $0.rawValue } as @Sendable (FSDeactivateOptions) -> Int", { $0.rawValue } as @Sendable (FSDeactivateOptions) -> Int)
        добавить("FSKit.FSDirectoryCookie.rawValue(FSDirectoryCookie)", "UInt64", "{ $0.rawValue } as @Sendable (FSDirectoryCookie) -> UInt64", { $0.rawValue } as @Sendable (FSDirectoryCookie) -> UInt64)
        добавить("FSKit.FSDirectoryVerifier.rawValue(FSDirectoryVerifier)", "UInt64", "{ $0.rawValue } as @Sendable (FSDirectoryVerifier) -> UInt64", { $0.rawValue } as @Sendable (FSDirectoryVerifier) -> UInt64)
        добавить("FSKit.FSError.Code.rawValue(FSError.Code)", "Int", "{ $0.rawValue } as @Sendable (FSError.Code) -> Int", { $0.rawValue } as @Sendable (FSError.Code) -> Int)
        добавить("FSKit.FSExtentType.rawValue(FSExtentType)", "Int", "{ $0.rawValue } as @Sendable (FSExtentType) -> Int", { $0.rawValue } as @Sendable (FSExtentType) -> Int)
        добавить("FSKit.FSItem.Attribute.rawValue(FSItem.Attribute)", "Int", "{ $0.rawValue } as @Sendable (FSItem.Attribute) -> Int", { $0.rawValue } as @Sendable (FSItem.Attribute) -> Int)
        добавить("FSKit.FSItem.Identifier.rawValue(FSItem.Identifier)", "UInt64", "{ $0.rawValue } as @Sendable (FSItem.Identifier) -> UInt64", { $0.rawValue } as @Sendable (FSItem.Identifier) -> UInt64)
        добавить("FSKit.FSItem.ItemType.rawValue(FSItem.ItemType)", "Int", "{ $0.rawValue } as @Sendable (FSItem.ItemType) -> Int", { $0.rawValue } as @Sendable (FSItem.ItemType) -> Int)
        добавить("FSKit.FSMatchResult.rawValue(FSMatchResult)", "Int", "{ $0.rawValue } as @Sendable (FSMatchResult) -> Int", { $0.rawValue } as @Sendable (FSMatchResult) -> Int)
        добавить("FSKit.FSOperationID.rawValue(FSOperationID)", "Int", "{ $0.rawValue } as @Sendable (FSOperationID) -> Int", { $0.rawValue } as @Sendable (FSOperationID) -> Int)
        добавить("FSKit.FSSyncFlags.rawValue(FSSyncFlags)", "Int", "{ $0.rawValue } as @Sendable (FSSyncFlags) -> Int", { $0.rawValue } as @Sendable (FSSyncFlags) -> Int)
        добавить("FSKit.FSVolume.AccessMask.rawValue(FSVolume.AccessMask)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.AccessMask) -> UInt", { $0.rawValue } as @Sendable (FSVolume.AccessMask) -> UInt)
        добавить("FSKit.FSVolume.CaseFormat.rawValue(FSVolume.CaseFormat)", "Int", "{ $0.rawValue } as @Sendable (FSVolume.CaseFormat) -> Int", { $0.rawValue } as @Sendable (FSVolume.CaseFormat) -> Int)
        добавить("FSKit.FSVolume.DataCacheMode.rawValue(FSVolume.DataCacheMode)", "Int", "{ $0.rawValue } as @Sendable (FSVolume.DataCacheMode) -> Int", { $0.rawValue } as @Sendable (FSVolume.DataCacheMode) -> Int)
        добавить("FSKit.FSVolume.ItemDeactivationOptions.rawValue(FSVolume.ItemDeactivationOptions)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.ItemDeactivationOptions) -> UInt", { $0.rawValue } as @Sendable (FSVolume.ItemDeactivationOptions) -> UInt)
        добавить("FSKit.FSVolume.KernelCacheCoherencyAction.rawValue(FSVolume.KernelCacheCoherencyAction)", "Int", "{ $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyAction) -> Int", { $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyAction) -> Int)
        добавить("FSKit.FSVolume.KernelCacheCoherencyType.rawValue(FSVolume.KernelCacheCoherencyType)", "Int", "{ $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyType) -> Int", { $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyType) -> Int)
        добавить("FSKit.FSVolume.MountOptions.rawValue(FSVolume.MountOptions)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.MountOptions) -> UInt", { $0.rawValue } as @Sendable (FSVolume.MountOptions) -> UInt)
        добавить("FSKit.FSVolume.OpenModes.rawValue(FSVolume.OpenModes)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.OpenModes) -> UInt", { $0.rawValue } as @Sendable (FSVolume.OpenModes) -> UInt)
        добавить("FSKit.FSVolume.PreallocateFlags.rawValue(FSVolume.PreallocateFlags)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.PreallocateFlags) -> UInt", { $0.rawValue } as @Sendable (FSVolume.PreallocateFlags) -> UInt)
        добавить("FSKit.FSVolume.RenameFlags.rawValue(FSVolume.RenameFlags)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.RenameFlags) -> UInt", { $0.rawValue } as @Sendable (FSVolume.RenameFlags) -> UInt)
        добавить("FSKit.FSVolume.SeekRegion.rawValue(FSVolume.SeekRegion)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.SeekRegion) -> UInt", { $0.rawValue } as @Sendable (FSVolume.SeekRegion) -> UInt)
        добавить("FSKit.FSVolume.SetXattrPolicy.rawValue(FSVolume.SetXattrPolicy)", "UInt", "{ $0.rawValue } as @Sendable (FSVolume.SetXattrPolicy) -> UInt", { $0.rawValue } as @Sendable (FSVolume.SetXattrPolicy) -> UInt)
    }
}
#endif
