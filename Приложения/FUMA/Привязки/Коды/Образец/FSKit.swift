// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import FSKit
import Foundation

@MainActor func примерFSKit(_ значения: inout [String: String]) {
    значения["FSKit.FSBlockmapFlags.init(rawValue:UInt)"] = String(FSBlockmapFlags.read.rawValue as UInt)
    значения["FSKit.FSCompleteIOFlags.init(rawValue:UInt)"] = String(FSCompleteIOFlags.read.rawValue as UInt)
    значения["FSKit.FSContainerState.init(rawValue:Int)"] = String(FSContainerState.active.rawValue as Int)
    значения["FSKit.FSDataCacheError.Code.init(rawValue:Int)"] = String(FSDataCacheError.Code.errorCacheFlushFailed.rawValue as Int)
    значения["FSKit.FSDeactivateOptions.init(rawValue:Int)"] = String(FSDeactivateOptions.force.rawValue as Int)
    значения["FSKit.FSDirectoryCookie.init(rawValue:UInt64)"] = String(FSDirectoryCookie.initial.rawValue as UInt64)
    значения["FSKit.FSDirectoryVerifier.init(rawValue:UInt64)"] = String(FSDirectoryVerifier.initial.rawValue as UInt64)
    значения["FSKit.FSError.Code.init(rawValue:Int)"] = String(FSError.Code.invalidDirectoryCookie.rawValue as Int)
    значения["FSKit.FSExtentType.init(rawValue:Int)"] = String(FSExtentType.data.rawValue as Int)
    значения["FSKit.FSItem.Attribute.init(rawValue:Int)"] = String(FSItem.Attribute.accessTime.rawValue as Int)
    значения["FSKit.FSItem.Identifier.init(rawValue:UInt64)"] = String(FSItem.Identifier.invalid.rawValue as UInt64)
    значения["FSKit.FSItem.ItemType.init(rawValue:Int)"] = String(FSItem.ItemType.blockDevice.rawValue as Int)
    значения["FSKit.FSMatchResult.init(rawValue:Int)"] = String(FSMatchResult.notRecognized.rawValue as Int)
    значения["FSKit.FSOperationID.init(rawValue:Int)"] = String(FSOperationID.unspecified.rawValue as Int)
    значения["FSKit.FSSyncFlags.init(rawValue:Int)"] = String(FSSyncFlags.dWait.rawValue as Int)
    значения["FSKit.FSVolume.AccessMask.init(rawValue:UInt)"] = String(FSVolume.AccessMask.addFile.rawValue as UInt)
    значения["FSKit.FSVolume.CaseFormat.init(rawValue:Int)"] = String(FSVolume.CaseFormat.insensitive.rawValue as Int)
    значения["FSKit.FSVolume.DataCacheMode.init(rawValue:Int)"] = String(FSVolume.DataCacheMode.none.rawValue as Int)
    значения["FSKit.FSVolume.ItemDeactivationOptions.init(rawValue:UInt)"] = String(FSVolume.ItemDeactivationOptions.always.rawValue as UInt)
    значения["FSKit.FSVolume.KernelCacheCoherencyAction.init(rawValue:Int)"] = String(FSVolume.KernelCacheCoherencyAction.invalidate.rawValue as Int)
    значения["FSKit.FSVolume.KernelCacheCoherencyType.init(rawValue:Int)"] = String(FSVolume.KernelCacheCoherencyType.noCache.rawValue as Int)
    значения["FSKit.FSVolume.MountOptions.init(rawValue:UInt)"] = String(FSVolume.MountOptions.readOnly.rawValue as UInt)
    значения["FSKit.FSVolume.OpenModes.init(rawValue:UInt)"] = String(FSVolume.OpenModes.read.rawValue as UInt)
    значения["FSKit.FSVolume.PreallocateFlags.init(rawValue:UInt)"] = String(FSVolume.PreallocateFlags.all.rawValue as UInt)
    значения["FSKit.FSVolume.RenameFlags.init(rawValue:UInt)"] = String(FSVolume.RenameFlags.exclusive.rawValue as UInt)
    значения["FSKit.FSVolume.SeekRegion.init(rawValue:UInt)"] = String(FSVolume.SeekRegion.data.rawValue as UInt)
    значения["FSKit.FSVolume.SetXattrPolicy.init(rawValue:UInt)"] = String(FSVolume.SetXattrPolicy.alwaysSet.rawValue as UInt)
}
