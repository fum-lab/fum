// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import FSKit
import Foundation

@MainActor func примерFSKit(_ числа: inout [String: String]) {
    числа["FSKit.FSBlockmapFlags.init(rawValue:UInt)"] = String(FSBlockmapFlags.read.rawValue as UInt)
    числа["FSKit.FSCompleteIOFlags.init(rawValue:UInt)"] = String(FSCompleteIOFlags.read.rawValue as UInt)
    числа["FSKit.FSContainerState.init(rawValue:Int)"] = String(FSContainerState.active.rawValue as Int)
    числа["FSKit.FSDataCacheError.Code.init(rawValue:Int)"] = String(FSDataCacheError.Code.errorCacheFlushFailed.rawValue as Int)
    числа["FSKit.FSDeactivateOptions.init(rawValue:Int)"] = String(FSDeactivateOptions.force.rawValue as Int)
    числа["FSKit.FSDirectoryCookie.init(rawValue:UInt64)"] = String(FSDirectoryCookie.initial.rawValue as UInt64)
    числа["FSKit.FSDirectoryVerifier.init(rawValue:UInt64)"] = String(FSDirectoryVerifier.initial.rawValue as UInt64)
    числа["FSKit.FSError.Code.init(rawValue:Int)"] = String(FSError.Code.invalidDirectoryCookie.rawValue as Int)
    числа["FSKit.FSExtentType.init(rawValue:Int)"] = String(FSExtentType.data.rawValue as Int)
    числа["FSKit.FSItem.Attribute.init(rawValue:Int)"] = String(FSItem.Attribute.accessTime.rawValue as Int)
    числа["FSKit.FSItem.Identifier.init(rawValue:UInt64)"] = String(FSItem.Identifier.invalid.rawValue as UInt64)
    числа["FSKit.FSItem.ItemType.init(rawValue:Int)"] = String(FSItem.ItemType.blockDevice.rawValue as Int)
    числа["FSKit.FSMatchResult.init(rawValue:Int)"] = String(FSMatchResult.notRecognized.rawValue as Int)
    числа["FSKit.FSOperationID.init(rawValue:Int)"] = String(FSOperationID.unspecified.rawValue as Int)
    числа["FSKit.FSSyncFlags.init(rawValue:Int)"] = String(FSSyncFlags.dWait.rawValue as Int)
    числа["FSKit.FSVolume.AccessMask.init(rawValue:UInt)"] = String(FSVolume.AccessMask.addFile.rawValue as UInt)
    числа["FSKit.FSVolume.CaseFormat.init(rawValue:Int)"] = String(FSVolume.CaseFormat.insensitive.rawValue as Int)
    числа["FSKit.FSVolume.DataCacheMode.init(rawValue:Int)"] = String(FSVolume.DataCacheMode.none.rawValue as Int)
    числа["FSKit.FSVolume.ItemDeactivationOptions.init(rawValue:UInt)"] = String(FSVolume.ItemDeactivationOptions.always.rawValue as UInt)
    числа["FSKit.FSVolume.KernelCacheCoherencyAction.init(rawValue:Int)"] = String(FSVolume.KernelCacheCoherencyAction.invalidate.rawValue as Int)
    числа["FSKit.FSVolume.KernelCacheCoherencyType.init(rawValue:Int)"] = String(FSVolume.KernelCacheCoherencyType.noCache.rawValue as Int)
    числа["FSKit.FSVolume.MountOptions.init(rawValue:UInt)"] = String(FSVolume.MountOptions.readOnly.rawValue as UInt)
    числа["FSKit.FSVolume.OpenModes.init(rawValue:UInt)"] = String(FSVolume.OpenModes.read.rawValue as UInt)
    числа["FSKit.FSVolume.PreallocateFlags.init(rawValue:UInt)"] = String(FSVolume.PreallocateFlags.all.rawValue as UInt)
    числа["FSKit.FSVolume.RenameFlags.init(rawValue:UInt)"] = String(FSVolume.RenameFlags.exclusive.rawValue as UInt)
    числа["FSKit.FSVolume.SeekRegion.init(rawValue:UInt)"] = String(FSVolume.SeekRegion.data.rawValue as UInt)
    числа["FSKit.FSVolume.SetXattrPolicy.init(rawValue:UInt)"] = String(FSVolume.SetXattrPolicy.alwaysSet.rawValue as UInt)
}
