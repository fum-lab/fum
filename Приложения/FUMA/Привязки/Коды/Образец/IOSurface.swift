// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOSurface

@MainActor func примерIOSurface(_ числа: inout [String: String]) {
    числа["IOSurface.IOSurfaceComponentName.init(rawValue:Int32)"] = String(IOSurfaceComponentName.alpha.rawValue as Int32)
    числа["IOSurface.IOSurfaceComponentRange.init(rawValue:Int32)"] = String(IOSurfaceComponentRange.fullRange.rawValue as Int32)
    числа["IOSurface.IOSurfaceComponentType.init(rawValue:Int32)"] = String(IOSurfaceComponentType.float.rawValue as Int32)
    числа["IOSurface.IOSurfaceLockOptions.init(rawValue:UInt32)"] = String(IOSurfaceLockOptions.avoidSync.rawValue as UInt32)
    числа["IOSurface.IOSurfaceMemoryLedgerFlags.init(rawValue:UInt32)"] = String(IOSurfaceMemoryLedgerFlags.noFootprint.rawValue as UInt32)
    числа["IOSurface.IOSurfaceMemoryLedgerTags.init(rawValue:Int32)"] = String(IOSurfaceMemoryLedgerTags.graphics.rawValue as Int32)
    числа["IOSurface.IOSurfacePurgeabilityState.init(rawValue:UInt32)"] = String(IOSurfacePurgeabilityState.purgeableEmpty.rawValue as UInt32)
    числа["IOSurface.IOSurfaceSubsampling.init(rawValue:Int32)"] = String(IOSurfaceSubsampling.subsampling411.rawValue as Int32)
}
