// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыIOSurface() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("IOSurface.IOSurfaceComponentName.rawValue(IOSurfaceComponentName)", "Int32", "{ $0.rawValue } as @Sendable (IOSurfaceComponentName) -> Int32", { $0.rawValue } as @Sendable (IOSurfaceComponentName) -> Int32)
        добавить("IOSurface.IOSurfaceComponentRange.rawValue(IOSurfaceComponentRange)", "Int32", "{ $0.rawValue } as @Sendable (IOSurfaceComponentRange) -> Int32", { $0.rawValue } as @Sendable (IOSurfaceComponentRange) -> Int32)
        добавить("IOSurface.IOSurfaceComponentType.rawValue(IOSurfaceComponentType)", "Int32", "{ $0.rawValue } as @Sendable (IOSurfaceComponentType) -> Int32", { $0.rawValue } as @Sendable (IOSurfaceComponentType) -> Int32)
        добавить("IOSurface.IOSurfaceLockOptions.rawValue(IOSurfaceLockOptions)", "UInt32", "{ $0.rawValue } as @Sendable (IOSurfaceLockOptions) -> UInt32", { $0.rawValue } as @Sendable (IOSurfaceLockOptions) -> UInt32)
        добавить("IOSurface.IOSurfaceMemoryLedgerFlags.rawValue(IOSurfaceMemoryLedgerFlags)", "UInt32", "{ $0.rawValue } as @Sendable (IOSurfaceMemoryLedgerFlags) -> UInt32", { $0.rawValue } as @Sendable (IOSurfaceMemoryLedgerFlags) -> UInt32)
        добавить("IOSurface.IOSurfaceMemoryLedgerTags.rawValue(IOSurfaceMemoryLedgerTags)", "Int32", "{ $0.rawValue } as @Sendable (IOSurfaceMemoryLedgerTags) -> Int32", { $0.rawValue } as @Sendable (IOSurfaceMemoryLedgerTags) -> Int32)
        добавить("IOSurface.IOSurfacePropertyKey.rawValue(IOSurfacePropertyKey)", "String", "{ $0.rawValue } as @Sendable (IOSurfacePropertyKey) -> String", { $0.rawValue } as @Sendable (IOSurfacePropertyKey) -> String)
        добавить("IOSurface.IOSurfacePurgeabilityState.rawValue(IOSurfacePurgeabilityState)", "UInt32", "{ $0.rawValue } as @Sendable (IOSurfacePurgeabilityState) -> UInt32", { $0.rawValue } as @Sendable (IOSurfacePurgeabilityState) -> UInt32)
        добавить("IOSurface.IOSurfaceSubsampling.rawValue(IOSurfaceSubsampling)", "Int32", "{ $0.rawValue } as @Sendable (IOSurfaceSubsampling) -> Int32", { $0.rawValue } as @Sendable (IOSurfaceSubsampling) -> Int32)
    }
}
#endif
