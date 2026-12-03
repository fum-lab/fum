// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CloudKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCloudKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CloudKit.CKAccountStatus.rawValue(CKAccountStatus)", "Int", "{ $0.rawValue } as @Sendable (CKAccountStatus) -> Int", { $0.rawValue } as @Sendable (CKAccountStatus) -> Int)
        добавить("CloudKit.CKContainer.ApplicationPermissions.rawValue(CKContainer.ApplicationPermissions)", "UInt", "{ $0.rawValue } as @Sendable (CKContainer.ApplicationPermissions) -> UInt", { $0.rawValue } as @Sendable (CKContainer.ApplicationPermissions) -> UInt)
        добавить("CloudKit.CKDatabase.Scope.rawValue(CKDatabase.Scope)", "Int", "{ $0.rawValue } as @Sendable (CKDatabase.Scope) -> Int", { $0.rawValue } as @Sendable (CKDatabase.Scope) -> Int)
        добавить("CloudKit.CKError.Code.rawValue(CKError.Code)", "Int", "{ $0.rawValue } as @Sendable (CKError.Code) -> Int", { $0.rawValue } as @Sendable (CKError.Code) -> Int)
        добавить("CloudKit.CKModifyRecordsOperation.RecordSavePolicy.rawValue(CKModifyRecordsOperation.RecordSavePolicy)", "Int", "{ $0.rawValue } as @Sendable (CKModifyRecordsOperation.RecordSavePolicy) -> Int", { $0.rawValue } as @Sendable (CKModifyRecordsOperation.RecordSavePolicy) -> Int)
        добавить("CloudKit.CKNotification.NotificationType.rawValue(CKNotification.NotificationType)", "Int", "{ $0.rawValue } as @Sendable (CKNotification.NotificationType) -> Int", { $0.rawValue } as @Sendable (CKNotification.NotificationType) -> Int)
        добавить("CloudKit.CKOperationGroup.TransferSize.rawValue(CKOperationGroup.TransferSize)", "Int", "{ $0.rawValue } as @Sendable (CKOperationGroup.TransferSize) -> Int", { $0.rawValue } as @Sendable (CKOperationGroup.TransferSize) -> Int)
        добавить("CloudKit.CKQueryNotification.Reason.rawValue(CKQueryNotification.Reason)", "Int", "{ $0.rawValue } as @Sendable (CKQueryNotification.Reason) -> Int", { $0.rawValue } as @Sendable (CKQueryNotification.Reason) -> Int)
        добавить("CloudKit.CKQuerySubscription.Options.rawValue(CKQuerySubscription.Options)", "UInt", "{ $0.rawValue } as @Sendable (CKQuerySubscription.Options) -> UInt", { $0.rawValue } as @Sendable (CKQuerySubscription.Options) -> UInt)
        добавить("CloudKit.CKRecord.ReferenceAction.rawValue(CKRecord.ReferenceAction)", "UInt", "{ $0.rawValue } as @Sendable (CKRecord.ReferenceAction) -> UInt", { $0.rawValue } as @Sendable (CKRecord.ReferenceAction) -> UInt)
        добавить("CloudKit.CKRecordZone.Capabilities.rawValue(CKRecordZone.Capabilities)", "UInt", "{ $0.rawValue } as @Sendable (CKRecordZone.Capabilities) -> UInt", { $0.rawValue } as @Sendable (CKRecordZone.Capabilities) -> UInt)
        добавить("CloudKit.CKRecordZone.EncryptionScope.rawValue(CKRecordZone.EncryptionScope)", "Int", "{ $0.rawValue } as @Sendable (CKRecordZone.EncryptionScope) -> Int", { $0.rawValue } as @Sendable (CKRecordZone.EncryptionScope) -> Int)
        добавить("CloudKit.CKShare.ParticipantAcceptanceStatus.rawValue(CKShare.ParticipantAcceptanceStatus)", "Int", "{ $0.rawValue } as @Sendable (CKShare.ParticipantAcceptanceStatus) -> Int", { $0.rawValue } as @Sendable (CKShare.ParticipantAcceptanceStatus) -> Int)
        добавить("CloudKit.CKShare.ParticipantPermission.rawValue(CKShare.ParticipantPermission)", "Int", "{ $0.rawValue } as @Sendable (CKShare.ParticipantPermission) -> Int", { $0.rawValue } as @Sendable (CKShare.ParticipantPermission) -> Int)
        добавить("CloudKit.CKShare.ParticipantRole.rawValue(CKShare.ParticipantRole)", "Int", "{ $0.rawValue } as @Sendable (CKShare.ParticipantRole) -> Int", { $0.rawValue } as @Sendable (CKShare.ParticipantRole) -> Int)
        добавить("CloudKit.CKSharingParticipantAccessOption.rawValue(CKSharingParticipantAccessOption)", "UInt", "{ $0.rawValue } as @Sendable (CKSharingParticipantAccessOption) -> UInt", { $0.rawValue } as @Sendable (CKSharingParticipantAccessOption) -> UInt)
        добавить("CloudKit.CKSharingParticipantPermissionOption.rawValue(CKSharingParticipantPermissionOption)", "UInt", "{ $0.rawValue } as @Sendable (CKSharingParticipantPermissionOption) -> UInt", { $0.rawValue } as @Sendable (CKSharingParticipantPermissionOption) -> UInt)
        добавить("CloudKit.CKSubscription.SubscriptionType.rawValue(CKSubscription.SubscriptionType)", "Int", "{ $0.rawValue } as @Sendable (CKSubscription.SubscriptionType) -> Int", { $0.rawValue } as @Sendable (CKSubscription.SubscriptionType) -> Int)
        добавить("CloudKit.CKSyncEngineAccountChangeType.rawValue(CKSyncEngineAccountChangeType)", "Int", "{ $0.rawValue } as @Sendable (CKSyncEngineAccountChangeType) -> Int", { $0.rawValue } as @Sendable (CKSyncEngineAccountChangeType) -> Int)
        добавить("CloudKit.CKSyncEngineEventType.rawValue(CKSyncEngineEventType)", "Int", "{ $0.rawValue } as @Sendable (CKSyncEngineEventType) -> Int", { $0.rawValue } as @Sendable (CKSyncEngineEventType) -> Int)
        добавить("CloudKit.CKSyncEnginePendingDatabaseChangeType.rawValue(CKSyncEnginePendingDatabaseChangeType)", "Int", "{ $0.rawValue } as @Sendable (CKSyncEnginePendingDatabaseChangeType) -> Int", { $0.rawValue } as @Sendable (CKSyncEnginePendingDatabaseChangeType) -> Int)
        добавить("CloudKit.CKSyncEnginePendingRecordZoneChangeType.rawValue(CKSyncEnginePendingRecordZoneChangeType)", "Int", "{ $0.rawValue } as @Sendable (CKSyncEnginePendingRecordZoneChangeType) -> Int", { $0.rawValue } as @Sendable (CKSyncEnginePendingRecordZoneChangeType) -> Int)
        добавить("CloudKit.CKSyncEngineSyncReason.rawValue(CKSyncEngineSyncReason)", "Int", "{ $0.rawValue } as @Sendable (CKSyncEngineSyncReason) -> Int", { $0.rawValue } as @Sendable (CKSyncEngineSyncReason) -> Int)
        добавить("CloudKit.CKSyncEngineZoneDeletionReason.rawValue(CKSyncEngineZoneDeletionReason)", "Int", "{ $0.rawValue } as @Sendable (CKSyncEngineZoneDeletionReason) -> Int", { $0.rawValue } as @Sendable (CKSyncEngineZoneDeletionReason) -> Int)
    }
}
#endif
