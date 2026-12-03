// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DiskArbitration
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd1c2c60db90dbb87ff1f88f7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DiskArbitration.DADisk.!=(DADisk,DADisk)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (DADisk, DADisk) -> Bool", { $0 != $1 } as @MainActor @Sendable (DADisk, DADisk) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DADisk.==(DADisk,DADisk)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (DADisk, DADisk) -> Bool", { $0 == $1 } as @MainActor @Sendable (DADisk, DADisk) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DADisk.hashValue(DADisk)", "Int", "{ $0.hashValue } as @MainActor @Sendable (DADisk) -> Int", { $0.hashValue } as @MainActor @Sendable (DADisk) -> Int, главныйАктор: true)
        добавить("DiskArbitration.DADiskCopyWholeDisk(DADisk)", "DADisk?", "DiskArbitration.DADiskCopyWholeDisk as @MainActor @Sendable (DADisk) -> DADisk?", DiskArbitration.DADiskCopyWholeDisk as @MainActor @Sendable (DADisk) -> DADisk?, главныйАктор: true)
        добавить("DiskArbitration.DADiskGetOptions(DADisk)", "DADiskOptions", "DiskArbitration.DADiskGetOptions as @MainActor @Sendable (DADisk) -> DADiskOptions", DiskArbitration.DADiskGetOptions as @MainActor @Sendable (DADisk) -> DADiskOptions, главныйАктор: true)
        добавить("DiskArbitration.DADiskIsClaimed(DADisk)", "Bool", "DiskArbitration.DADiskIsClaimed as @MainActor @Sendable (DADisk) -> Bool", DiskArbitration.DADiskIsClaimed as @MainActor @Sendable (DADisk) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DADiskUnclaim(DADisk)", "Void", "DiskArbitration.DADiskUnclaim as @MainActor @Sendable (DADisk) -> Void", DiskArbitration.DADiskUnclaim as @MainActor @Sendable (DADisk) -> Void, главныйАктор: true)
        добавить("DiskArbitration.DADissenter.!=(DADissenter,DADissenter)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (DADissenter, DADissenter) -> Bool", { $0 != $1 } as @MainActor @Sendable (DADissenter, DADissenter) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DADissenter.==(DADissenter,DADissenter)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (DADissenter, DADissenter) -> Bool", { $0 == $1 } as @MainActor @Sendable (DADissenter, DADissenter) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DADissenter.hashValue(DADissenter)", "Int", "{ $0.hashValue } as @MainActor @Sendable (DADissenter) -> Int", { $0.hashValue } as @MainActor @Sendable (DADissenter) -> Int, главныйАктор: true)
        добавить("DiskArbitration.DASession.!=(DASession,DASession)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (DASession, DASession) -> Bool", { $0 != $1 } as @MainActor @Sendable (DASession, DASession) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DASession.==(DASession,DASession)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (DASession, DASession) -> Bool", { $0 == $1 } as @MainActor @Sendable (DASession, DASession) -> Bool, главныйАктор: true)
        добавить("DiskArbitration.DASession.hashValue(DASession)", "Int", "{ $0.hashValue } as @MainActor @Sendable (DASession) -> Int", { $0.hashValue } as @MainActor @Sendable (DASession) -> Int, главныйАктор: true)
        добавить("DiskArbitration.kDADiskClaimOptionDefault() get", "Int", "{ DiskArbitration.kDADiskClaimOptionDefault } as @Sendable () -> Int", { DiskArbitration.kDADiskClaimOptionDefault } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskEjectOptionDefault() get", "Int", "{ DiskArbitration.kDADiskEjectOptionDefault } as @Sendable () -> Int", { DiskArbitration.kDADiskEjectOptionDefault } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskMountOptionDefault() get", "Int", "{ DiskArbitration.kDADiskMountOptionDefault } as @Sendable () -> Int", { DiskArbitration.kDADiskMountOptionDefault } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskMountOptionNoFollow() get", "Int", "{ DiskArbitration.kDADiskMountOptionNoFollow } as @Sendable () -> Int", { DiskArbitration.kDADiskMountOptionNoFollow } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskMountOptionWhole() get", "Int", "{ DiskArbitration.kDADiskMountOptionWhole } as @Sendable () -> Int", { DiskArbitration.kDADiskMountOptionWhole } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskOptionDefault() get", "Int", "{ DiskArbitration.kDADiskOptionDefault } as @Sendable () -> Int", { DiskArbitration.kDADiskOptionDefault } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskRenameOptionDefault() get", "Int", "{ DiskArbitration.kDADiskRenameOptionDefault } as @Sendable () -> Int", { DiskArbitration.kDADiskRenameOptionDefault } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskUnmountOptionDefault() get", "Int", "{ DiskArbitration.kDADiskUnmountOptionDefault } as @Sendable () -> Int", { DiskArbitration.kDADiskUnmountOptionDefault } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskUnmountOptionForce() get", "Int", "{ DiskArbitration.kDADiskUnmountOptionForce } as @Sendable () -> Int", { DiskArbitration.kDADiskUnmountOptionForce } as @Sendable () -> Int)
        добавить("DiskArbitration.kDADiskUnmountOptionWhole() get", "Int", "{ DiskArbitration.kDADiskUnmountOptionWhole } as @Sendable () -> Int", { DiskArbitration.kDADiskUnmountOptionWhole } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnBadArgument() get", "Int", "{ DiskArbitration.kDAReturnBadArgument } as @Sendable () -> Int", { DiskArbitration.kDAReturnBadArgument } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnBusy() get", "Int", "{ DiskArbitration.kDAReturnBusy } as @Sendable () -> Int", { DiskArbitration.kDAReturnBusy } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnError() get", "Int", "{ DiskArbitration.kDAReturnError } as @Sendable () -> Int", { DiskArbitration.kDAReturnError } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnExclusiveAccess() get", "Int", "{ DiskArbitration.kDAReturnExclusiveAccess } as @Sendable () -> Int", { DiskArbitration.kDAReturnExclusiveAccess } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNoResources() get", "Int", "{ DiskArbitration.kDAReturnNoResources } as @Sendable () -> Int", { DiskArbitration.kDAReturnNoResources } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNotFound() get", "Int", "{ DiskArbitration.kDAReturnNotFound } as @Sendable () -> Int", { DiskArbitration.kDAReturnNotFound } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNotMounted() get", "Int", "{ DiskArbitration.kDAReturnNotMounted } as @Sendable () -> Int", { DiskArbitration.kDAReturnNotMounted } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNotPermitted() get", "Int", "{ DiskArbitration.kDAReturnNotPermitted } as @Sendable () -> Int", { DiskArbitration.kDAReturnNotPermitted } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNotPrivileged() get", "Int", "{ DiskArbitration.kDAReturnNotPrivileged } as @Sendable () -> Int", { DiskArbitration.kDAReturnNotPrivileged } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNotReady() get", "Int", "{ DiskArbitration.kDAReturnNotReady } as @Sendable () -> Int", { DiskArbitration.kDAReturnNotReady } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnNotWritable() get", "Int", "{ DiskArbitration.kDAReturnNotWritable } as @Sendable () -> Int", { DiskArbitration.kDAReturnNotWritable } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnSuccess() get", "Int", "{ DiskArbitration.kDAReturnSuccess } as @Sendable () -> Int", { DiskArbitration.kDAReturnSuccess } as @Sendable () -> Int)
        добавить("DiskArbitration.kDAReturnUnsupported() get", "Int", "{ DiskArbitration.kDAReturnUnsupported } as @Sendable () -> Int", { DiskArbitration.kDAReturnUnsupported } as @Sendable () -> Int)
    }
}
#endif
