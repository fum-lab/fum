// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import notify

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb858ed44a99202f20cf43d38_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("notify.NOTIFY_REUSE() get", "Int32", "{ notify.NOTIFY_REUSE } as @Sendable () -> Int32", { notify.NOTIFY_REUSE } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_FAILED() get", "Int32", "{ notify.NOTIFY_STATUS_FAILED } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_FAILED } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_INVALID_FILE() get", "Int32", "{ notify.NOTIFY_STATUS_INVALID_FILE } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_INVALID_FILE } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_INVALID_NAME() get", "Int32", "{ notify.NOTIFY_STATUS_INVALID_NAME } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_INVALID_NAME } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_INVALID_PORT() get", "Int32", "{ notify.NOTIFY_STATUS_INVALID_PORT } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_INVALID_PORT } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_INVALID_REQUEST() get", "Int32", "{ notify.NOTIFY_STATUS_INVALID_REQUEST } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_INVALID_REQUEST } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_INVALID_SIGNAL() get", "Int32", "{ notify.NOTIFY_STATUS_INVALID_SIGNAL } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_INVALID_SIGNAL } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_INVALID_TOKEN() get", "Int32", "{ notify.NOTIFY_STATUS_INVALID_TOKEN } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_INVALID_TOKEN } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_NOT_AUTHORIZED() get", "Int32", "{ notify.NOTIFY_STATUS_NOT_AUTHORIZED } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_NOT_AUTHORIZED } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_NULL_INPUT() get", "Int32", "{ notify.NOTIFY_STATUS_NULL_INPUT } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_NULL_INPUT } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_OK() get", "Int32", "{ notify.NOTIFY_STATUS_OK } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_OK } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_OPT_DISABLE() get", "Int32", "{ notify.NOTIFY_STATUS_OPT_DISABLE } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_OPT_DISABLE } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_STATUS_SERVER_NOT_FOUND() get", "Int32", "{ notify.NOTIFY_STATUS_SERVER_NOT_FOUND } as @Sendable () -> Int32", { notify.NOTIFY_STATUS_SERVER_NOT_FOUND } as @Sendable () -> Int32)
        добавить("notify.NOTIFY_TOKEN_INVALID() get", "Int32", "{ notify.NOTIFY_TOKEN_INVALID } as @Sendable () -> Int32", { notify.NOTIFY_TOKEN_INVALID } as @Sendable () -> Int32)
        добавить("notify.kNotifyASLDBUpdate() get", "String", "{ notify.kNotifyASLDBUpdate } as @Sendable () -> String", { notify.kNotifyASLDBUpdate } as @Sendable () -> String)
        добавить("notify.kNotifyClockSet() get", "String", "{ notify.kNotifyClockSet } as @Sendable () -> String", { notify.kNotifyClockSet } as @Sendable () -> String)
        добавить("notify.kNotifyDSCacheInvalidation() get", "String", "{ notify.kNotifyDSCacheInvalidation } as @Sendable () -> String", { notify.kNotifyDSCacheInvalidation } as @Sendable () -> String)
        добавить("notify.kNotifyDSCacheInvalidationGroup() get", "String", "{ notify.kNotifyDSCacheInvalidationGroup } as @Sendable () -> String", { notify.kNotifyDSCacheInvalidationGroup } as @Sendable () -> String)
        добавить("notify.kNotifyDSCacheInvalidationHost() get", "String", "{ notify.kNotifyDSCacheInvalidationHost } as @Sendable () -> String", { notify.kNotifyDSCacheInvalidationHost } as @Sendable () -> String)
        добавить("notify.kNotifyDSCacheInvalidationService() get", "String", "{ notify.kNotifyDSCacheInvalidationService } as @Sendable () -> String", { notify.kNotifyDSCacheInvalidationService } as @Sendable () -> String)
        добавить("notify.kNotifyDSCacheInvalidationUser() get", "String", "{ notify.kNotifyDSCacheInvalidationUser } as @Sendable () -> String", { notify.kNotifyDSCacheInvalidationUser } as @Sendable () -> String)
        добавить("notify.kNotifySCHostNameChange() get", "String", "{ notify.kNotifySCHostNameChange } as @Sendable () -> String", { notify.kNotifySCHostNameChange } as @Sendable () -> String)
        добавить("notify.kNotifySCNetworkChange() get", "String", "{ notify.kNotifySCNetworkChange } as @Sendable () -> String", { notify.kNotifySCNetworkChange } as @Sendable () -> String)
        добавить("notify.kNotifyTimeZoneChange() get", "String", "{ notify.kNotifyTimeZoneChange } as @Sendable () -> String", { notify.kNotifyTimeZoneChange } as @Sendable () -> String)
        добавить("notify.kNotifyVFSLowDiskSpace() get", "String", "{ notify.kNotifyVFSLowDiskSpace } as @Sendable () -> String", { notify.kNotifyVFSLowDiskSpace } as @Sendable () -> String)
        добавить("notify.kNotifyVFSLowDiskSpaceOtherFS() get", "String", "{ notify.kNotifyVFSLowDiskSpaceOtherFS } as @Sendable () -> String", { notify.kNotifyVFSLowDiskSpaceOtherFS } as @Sendable () -> String)
        добавить("notify.kNotifyVFSLowDiskSpaceRootFS() get", "String", "{ notify.kNotifyVFSLowDiskSpaceRootFS } as @Sendable () -> String", { notify.kNotifyVFSLowDiskSpaceRootFS } as @Sendable () -> String)
        добавить("notify.kNotifyVFSMount() get", "String", "{ notify.kNotifyVFSMount } as @Sendable () -> String", { notify.kNotifyVFSMount } as @Sendable () -> String)
        добавить("notify.kNotifyVFSUnmount() get", "String", "{ notify.kNotifyVFSUnmount } as @Sendable () -> String", { notify.kNotifyVFSUnmount } as @Sendable () -> String)
        добавить("notify.kNotifyVFSUpdate() get", "String", "{ notify.kNotifyVFSUpdate } as @Sendable () -> String", { notify.kNotifyVFSUpdate } as @Sendable () -> String)
        добавить("notify.notify_cancel(Int32)", "UInt32", "notify.notify_cancel as @Sendable (Int32) -> UInt32", notify.notify_cancel as @Sendable (Int32) -> UInt32)
        добавить("notify.notify_is_valid_token(Int32)", "Bool", "notify.notify_is_valid_token as @Sendable (Int32) -> Bool", notify.notify_is_valid_token as @Sendable (Int32) -> Bool)
        добавить("notify.notify_resume(Int32)", "UInt32", "notify.notify_resume as @Sendable (Int32) -> UInt32", notify.notify_resume as @Sendable (Int32) -> UInt32)
        добавить("notify.notify_set_state(Int32,UInt64)", "UInt32", "notify.notify_set_state as @Sendable (Int32, UInt64) -> UInt32", notify.notify_set_state as @Sendable (Int32, UInt64) -> UInt32)
        добавить("notify.notify_suspend(Int32)", "UInt32", "notify.notify_suspend as @Sendable (Int32) -> UInt32", notify.notify_suspend as @Sendable (Int32) -> UInt32)
    }
}
#endif
