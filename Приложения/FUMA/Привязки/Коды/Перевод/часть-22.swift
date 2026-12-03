// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CloudKit
import Foundation
@MainActor func часть3312(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKAccountStatus.available()", { CKAccountStatus.available } as @Sendable () -> CKAccountStatus)
    } else {
        try обработать("CloudKit.CKAccountStatus.available()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKAccountStatus.rawValue(CKAccountStatus)", { $0.rawValue } as @Sendable (CKAccountStatus) -> Int)
    } else {
        try обработать("CloudKit.CKAccountStatus.rawValue(CKAccountStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3315(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKAccountStatus.init(rawValue:Int)", { CKAccountStatus(rawValue: $0) } as @Sendable (Int) -> CKAccountStatus?)
    } else {
        try обработать("CloudKit.CKAccountStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKAccountStatus.rawValue(CKAccountStatus)", { $0.rawValue } as @Sendable (CKAccountStatus) -> Int)
    } else {
        try обработать("CloudKit.CKAccountStatus.rawValue(CKAccountStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3318(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKContainer.ApplicationPermissions.init(rawValue:UInt)", { CKContainer.ApplicationPermissions(rawValue: $0) } as @Sendable (UInt) -> CKContainer.ApplicationPermissions)
    } else {
        try обработать("CloudKit.CKContainer.ApplicationPermissions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKContainer.ApplicationPermissions.rawValue(CKContainer.ApplicationPermissions)", { $0.rawValue } as @Sendable (CKContainer.ApplicationPermissions) -> UInt)
    } else {
        try обработать("CloudKit.CKContainer.ApplicationPermissions.rawValue(CKContainer.ApplicationPermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3321(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKDatabase.Scope.shared()", { CKDatabase.Scope.shared } as @Sendable () -> CKDatabase.Scope)
    } else {
        try обработать("CloudKit.CKDatabase.Scope.shared()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKDatabase.Scope.rawValue(CKDatabase.Scope)", { $0.rawValue } as @Sendable (CKDatabase.Scope) -> Int)
    } else {
        try обработать("CloudKit.CKDatabase.Scope.rawValue(CKDatabase.Scope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3324(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKDatabase.Scope.init(rawValue:Int)", { CKDatabase.Scope(rawValue: $0) } as @Sendable (Int) -> CKDatabase.Scope?)
    } else {
        try обработать("CloudKit.CKDatabase.Scope.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKDatabase.Scope.rawValue(CKDatabase.Scope)", { $0.rawValue } as @Sendable (CKDatabase.Scope) -> Int)
    } else {
        try обработать("CloudKit.CKDatabase.Scope.rawValue(CKDatabase.Scope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3327(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKError.Code.accountTemporarilyUnavailable()", { CKError.Code.accountTemporarilyUnavailable } as @Sendable () -> CKError.Code)
    } else {
        try обработать("CloudKit.CKError.Code.accountTemporarilyUnavailable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKError.Code.rawValue(CKError.Code)", { $0.rawValue } as @Sendable (CKError.Code) -> Int)
    } else {
        try обработать("CloudKit.CKError.Code.rawValue(CKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3330(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKError.Code.init(rawValue:Int)", { CKError.Code(rawValue: $0) } as @Sendable (Int) -> CKError.Code?)
    } else {
        try обработать("CloudKit.CKError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKError.Code.rawValue(CKError.Code)", { $0.rawValue } as @Sendable (CKError.Code) -> Int)
    } else {
        try обработать("CloudKit.CKError.Code.rawValue(CKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3333(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKModifyRecordsOperation.RecordSavePolicy.allKeys()", { CKModifyRecordsOperation.RecordSavePolicy.allKeys } as @Sendable () -> CKModifyRecordsOperation.RecordSavePolicy)
    } else {
        try обработать("CloudKit.CKModifyRecordsOperation.RecordSavePolicy.allKeys()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKModifyRecordsOperation.RecordSavePolicy.rawValue(CKModifyRecordsOperation.RecordSavePolicy)", { $0.rawValue } as @Sendable (CKModifyRecordsOperation.RecordSavePolicy) -> Int)
    } else {
        try обработать("CloudKit.CKModifyRecordsOperation.RecordSavePolicy.rawValue(CKModifyRecordsOperation.RecordSavePolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3336(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKModifyRecordsOperation.RecordSavePolicy.init(rawValue:Int)", { CKModifyRecordsOperation.RecordSavePolicy(rawValue: $0) } as @Sendable (Int) -> CKModifyRecordsOperation.RecordSavePolicy?)
    } else {
        try обработать("CloudKit.CKModifyRecordsOperation.RecordSavePolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKModifyRecordsOperation.RecordSavePolicy.rawValue(CKModifyRecordsOperation.RecordSavePolicy)", { $0.rawValue } as @Sendable (CKModifyRecordsOperation.RecordSavePolicy) -> Int)
    } else {
        try обработать("CloudKit.CKModifyRecordsOperation.RecordSavePolicy.rawValue(CKModifyRecordsOperation.RecordSavePolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3339(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKNotification.NotificationType.database()", { CKNotification.NotificationType.database } as @Sendable () -> CKNotification.NotificationType)
    } else {
        try обработать("CloudKit.CKNotification.NotificationType.database()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKNotification.NotificationType.rawValue(CKNotification.NotificationType)", { $0.rawValue } as @Sendable (CKNotification.NotificationType) -> Int)
    } else {
        try обработать("CloudKit.CKNotification.NotificationType.rawValue(CKNotification.NotificationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3342(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKNotification.NotificationType.init(rawValue:Int)", { CKNotification.NotificationType(rawValue: $0) } as @Sendable (Int) -> CKNotification.NotificationType?)
    } else {
        try обработать("CloudKit.CKNotification.NotificationType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKNotification.NotificationType.rawValue(CKNotification.NotificationType)", { $0.rawValue } as @Sendable (CKNotification.NotificationType) -> Int)
    } else {
        try обработать("CloudKit.CKNotification.NotificationType.rawValue(CKNotification.NotificationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3345(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKOperationGroup.TransferSize.gigabytes()", { CKOperationGroup.TransferSize.gigabytes } as @Sendable () -> CKOperationGroup.TransferSize)
    } else {
        try обработать("CloudKit.CKOperationGroup.TransferSize.gigabytes()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKOperationGroup.TransferSize.rawValue(CKOperationGroup.TransferSize)", { $0.rawValue } as @Sendable (CKOperationGroup.TransferSize) -> Int)
    } else {
        try обработать("CloudKit.CKOperationGroup.TransferSize.rawValue(CKOperationGroup.TransferSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3348(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKOperationGroup.TransferSize.init(rawValue:Int)", { CKOperationGroup.TransferSize(rawValue: $0) } as @Sendable (Int) -> CKOperationGroup.TransferSize?)
    } else {
        try обработать("CloudKit.CKOperationGroup.TransferSize.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKOperationGroup.TransferSize.rawValue(CKOperationGroup.TransferSize)", { $0.rawValue } as @Sendable (CKOperationGroup.TransferSize) -> Int)
    } else {
        try обработать("CloudKit.CKOperationGroup.TransferSize.rawValue(CKOperationGroup.TransferSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3351(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQueryNotification.Reason.recordCreated()", { CKQueryNotification.Reason.recordCreated } as @Sendable () -> CKQueryNotification.Reason)
    } else {
        try обработать("CloudKit.CKQueryNotification.Reason.recordCreated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQueryNotification.Reason.rawValue(CKQueryNotification.Reason)", { $0.rawValue } as @Sendable (CKQueryNotification.Reason) -> Int)
    } else {
        try обработать("CloudKit.CKQueryNotification.Reason.rawValue(CKQueryNotification.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3354(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQueryNotification.Reason.init(rawValue:Int)", { CKQueryNotification.Reason(rawValue: $0) } as @Sendable (Int) -> CKQueryNotification.Reason?)
    } else {
        try обработать("CloudKit.CKQueryNotification.Reason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQueryNotification.Reason.rawValue(CKQueryNotification.Reason)", { $0.rawValue } as @Sendable (CKQueryNotification.Reason) -> Int)
    } else {
        try обработать("CloudKit.CKQueryNotification.Reason.rawValue(CKQueryNotification.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3357(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQuerySubscription.Options.firesOnRecordCreation()", { CKQuerySubscription.Options.firesOnRecordCreation } as @Sendable () -> CKQuerySubscription.Options)
    } else {
        try обработать("CloudKit.CKQuerySubscription.Options.firesOnRecordCreation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQuerySubscription.Options.rawValue(CKQuerySubscription.Options)", { $0.rawValue } as @Sendable (CKQuerySubscription.Options) -> UInt)
    } else {
        try обработать("CloudKit.CKQuerySubscription.Options.rawValue(CKQuerySubscription.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3360(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQuerySubscription.Options.init(rawValue:UInt)", { CKQuerySubscription.Options(rawValue: $0) } as @Sendable (UInt) -> CKQuerySubscription.Options)
    } else {
        try обработать("CloudKit.CKQuerySubscription.Options.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKQuerySubscription.Options.rawValue(CKQuerySubscription.Options)", { $0.rawValue } as @Sendable (CKQuerySubscription.Options) -> UInt)
    } else {
        try обработать("CloudKit.CKQuerySubscription.Options.rawValue(CKQuerySubscription.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3363(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecord.ReferenceAction.deleteSelf()", { CKRecord.ReferenceAction.deleteSelf } as @Sendable () -> CKRecord.ReferenceAction)
    } else {
        try обработать("CloudKit.CKRecord.ReferenceAction.deleteSelf()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecord.ReferenceAction.rawValue(CKRecord.ReferenceAction)", { $0.rawValue } as @Sendable (CKRecord.ReferenceAction) -> UInt)
    } else {
        try обработать("CloudKit.CKRecord.ReferenceAction.rawValue(CKRecord.ReferenceAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3366(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecord.ReferenceAction.init(rawValue:UInt)", { CKRecord.ReferenceAction(rawValue: $0) } as @Sendable (UInt) -> CKRecord.ReferenceAction?)
    } else {
        try обработать("CloudKit.CKRecord.ReferenceAction.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecord.ReferenceAction.rawValue(CKRecord.ReferenceAction)", { $0.rawValue } as @Sendable (CKRecord.ReferenceAction) -> UInt)
    } else {
        try обработать("CloudKit.CKRecord.ReferenceAction.rawValue(CKRecord.ReferenceAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3369(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.Capabilities.atomic()", { CKRecordZone.Capabilities.atomic } as @Sendable () -> CKRecordZone.Capabilities)
    } else {
        try обработать("CloudKit.CKRecordZone.Capabilities.atomic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.Capabilities.rawValue(CKRecordZone.Capabilities)", { $0.rawValue } as @Sendable (CKRecordZone.Capabilities) -> UInt)
    } else {
        try обработать("CloudKit.CKRecordZone.Capabilities.rawValue(CKRecordZone.Capabilities)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3372(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.Capabilities.init(rawValue:UInt)", { CKRecordZone.Capabilities(rawValue: $0) } as @Sendable (UInt) -> CKRecordZone.Capabilities)
    } else {
        try обработать("CloudKit.CKRecordZone.Capabilities.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.Capabilities.rawValue(CKRecordZone.Capabilities)", { $0.rawValue } as @Sendable (CKRecordZone.Capabilities) -> UInt)
    } else {
        try обработать("CloudKit.CKRecordZone.Capabilities.rawValue(CKRecordZone.Capabilities)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3375(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.EncryptionScope.perRecord()", { CKRecordZone.EncryptionScope.perRecord } as @Sendable () -> CKRecordZone.EncryptionScope)
    } else {
        try обработать("CloudKit.CKRecordZone.EncryptionScope.perRecord()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.EncryptionScope.rawValue(CKRecordZone.EncryptionScope)", { $0.rawValue } as @Sendable (CKRecordZone.EncryptionScope) -> Int)
    } else {
        try обработать("CloudKit.CKRecordZone.EncryptionScope.rawValue(CKRecordZone.EncryptionScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3378(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.EncryptionScope.init(rawValue:Int)", { CKRecordZone.EncryptionScope(rawValue: $0) } as @Sendable (Int) -> CKRecordZone.EncryptionScope?)
    } else {
        try обработать("CloudKit.CKRecordZone.EncryptionScope.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKRecordZone.EncryptionScope.rawValue(CKRecordZone.EncryptionScope)", { $0.rawValue } as @Sendable (CKRecordZone.EncryptionScope) -> Int)
    } else {
        try обработать("CloudKit.CKRecordZone.EncryptionScope.rawValue(CKRecordZone.EncryptionScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3381(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantAcceptanceStatus.accepted()", { CKShare.ParticipantAcceptanceStatus.accepted } as @Sendable () -> CKShare.ParticipantAcceptanceStatus)
    } else {
        try обработать("CloudKit.CKShare.ParticipantAcceptanceStatus.accepted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantAcceptanceStatus.rawValue(CKShare.ParticipantAcceptanceStatus)", { $0.rawValue } as @Sendable (CKShare.ParticipantAcceptanceStatus) -> Int)
    } else {
        try обработать("CloudKit.CKShare.ParticipantAcceptanceStatus.rawValue(CKShare.ParticipantAcceptanceStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3384(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantAcceptanceStatus.init(rawValue:Int)", { CKShare.ParticipantAcceptanceStatus(rawValue: $0) } as @Sendable (Int) -> CKShare.ParticipantAcceptanceStatus?)
    } else {
        try обработать("CloudKit.CKShare.ParticipantAcceptanceStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantAcceptanceStatus.rawValue(CKShare.ParticipantAcceptanceStatus)", { $0.rawValue } as @Sendable (CKShare.ParticipantAcceptanceStatus) -> Int)
    } else {
        try обработать("CloudKit.CKShare.ParticipantAcceptanceStatus.rawValue(CKShare.ParticipantAcceptanceStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3387(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantPermission.none()", { CKShare.ParticipantPermission.none } as @Sendable () -> CKShare.ParticipantPermission)
    } else {
        try обработать("CloudKit.CKShare.ParticipantPermission.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantPermission.rawValue(CKShare.ParticipantPermission)", { $0.rawValue } as @Sendable (CKShare.ParticipantPermission) -> Int)
    } else {
        try обработать("CloudKit.CKShare.ParticipantPermission.rawValue(CKShare.ParticipantPermission)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3390(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantPermission.init(rawValue:Int)", { CKShare.ParticipantPermission(rawValue: $0) } as @Sendable (Int) -> CKShare.ParticipantPermission?)
    } else {
        try обработать("CloudKit.CKShare.ParticipantPermission.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantPermission.rawValue(CKShare.ParticipantPermission)", { $0.rawValue } as @Sendable (CKShare.ParticipantPermission) -> Int)
    } else {
        try обработать("CloudKit.CKShare.ParticipantPermission.rawValue(CKShare.ParticipantPermission)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3393(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantRole.administrator()", { CKShare.ParticipantRole.administrator } as @Sendable () -> CKShare.ParticipantRole)
    } else {
        try обработать("CloudKit.CKShare.ParticipantRole.administrator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantRole.rawValue(CKShare.ParticipantRole)", { $0.rawValue } as @Sendable (CKShare.ParticipantRole) -> Int)
    } else {
        try обработать("CloudKit.CKShare.ParticipantRole.rawValue(CKShare.ParticipantRole)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3396(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantRole.init(rawValue:Int)", { CKShare.ParticipantRole(rawValue: $0) } as @Sendable (Int) -> CKShare.ParticipantRole?)
    } else {
        try обработать("CloudKit.CKShare.ParticipantRole.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKShare.ParticipantRole.rawValue(CKShare.ParticipantRole)", { $0.rawValue } as @Sendable (CKShare.ParticipantRole) -> Int)
    } else {
        try обработать("CloudKit.CKShare.ParticipantRole.rawValue(CKShare.ParticipantRole)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3399(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantAccessOption.any()", { CKSharingParticipantAccessOption.any } as @Sendable () -> CKSharingParticipantAccessOption)
    } else {
        try обработать("CloudKit.CKSharingParticipantAccessOption.any()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantAccessOption.rawValue(CKSharingParticipantAccessOption)", { $0.rawValue } as @Sendable (CKSharingParticipantAccessOption) -> UInt)
    } else {
        try обработать("CloudKit.CKSharingParticipantAccessOption.rawValue(CKSharingParticipantAccessOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3402(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantAccessOption.init(rawValue:UInt)", { CKSharingParticipantAccessOption(rawValue: $0) } as @Sendable (UInt) -> CKSharingParticipantAccessOption)
    } else {
        try обработать("CloudKit.CKSharingParticipantAccessOption.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantAccessOption.rawValue(CKSharingParticipantAccessOption)", { $0.rawValue } as @Sendable (CKSharingParticipantAccessOption) -> UInt)
    } else {
        try обработать("CloudKit.CKSharingParticipantAccessOption.rawValue(CKSharingParticipantAccessOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3405(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantPermissionOption.any()", { CKSharingParticipantPermissionOption.any } as @Sendable () -> CKSharingParticipantPermissionOption)
    } else {
        try обработать("CloudKit.CKSharingParticipantPermissionOption.any()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantPermissionOption.rawValue(CKSharingParticipantPermissionOption)", { $0.rawValue } as @Sendable (CKSharingParticipantPermissionOption) -> UInt)
    } else {
        try обработать("CloudKit.CKSharingParticipantPermissionOption.rawValue(CKSharingParticipantPermissionOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3408(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantPermissionOption.init(rawValue:UInt)", { CKSharingParticipantPermissionOption(rawValue: $0) } as @Sendable (UInt) -> CKSharingParticipantPermissionOption)
    } else {
        try обработать("CloudKit.CKSharingParticipantPermissionOption.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSharingParticipantPermissionOption.rawValue(CKSharingParticipantPermissionOption)", { $0.rawValue } as @Sendable (CKSharingParticipantPermissionOption) -> UInt)
    } else {
        try обработать("CloudKit.CKSharingParticipantPermissionOption.rawValue(CKSharingParticipantPermissionOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3411(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSubscription.SubscriptionType.database()", { CKSubscription.SubscriptionType.database } as @Sendable () -> CKSubscription.SubscriptionType)
    } else {
        try обработать("CloudKit.CKSubscription.SubscriptionType.database()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSubscription.SubscriptionType.rawValue(CKSubscription.SubscriptionType)", { $0.rawValue } as @Sendable (CKSubscription.SubscriptionType) -> Int)
    } else {
        try обработать("CloudKit.CKSubscription.SubscriptionType.rawValue(CKSubscription.SubscriptionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3414(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSubscription.SubscriptionType.init(rawValue:Int)", { CKSubscription.SubscriptionType(rawValue: $0) } as @Sendable (Int) -> CKSubscription.SubscriptionType?)
    } else {
        try обработать("CloudKit.CKSubscription.SubscriptionType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSubscription.SubscriptionType.rawValue(CKSubscription.SubscriptionType)", { $0.rawValue } as @Sendable (CKSubscription.SubscriptionType) -> Int)
    } else {
        try обработать("CloudKit.CKSubscription.SubscriptionType.rawValue(CKSubscription.SubscriptionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3417(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineAccountChangeType.signIn()", { CKSyncEngineAccountChangeType.signIn } as @Sendable () -> CKSyncEngineAccountChangeType)
    } else {
        try обработать("CloudKit.CKSyncEngineAccountChangeType.signIn()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineAccountChangeType.rawValue(CKSyncEngineAccountChangeType)", { $0.rawValue } as @Sendable (CKSyncEngineAccountChangeType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineAccountChangeType.rawValue(CKSyncEngineAccountChangeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3420(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineAccountChangeType.init(rawValue:Int)", { CKSyncEngineAccountChangeType(rawValue: $0) } as @Sendable (Int) -> CKSyncEngineAccountChangeType?)
    } else {
        try обработать("CloudKit.CKSyncEngineAccountChangeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineAccountChangeType.rawValue(CKSyncEngineAccountChangeType)", { $0.rawValue } as @Sendable (CKSyncEngineAccountChangeType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineAccountChangeType.rawValue(CKSyncEngineAccountChangeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3423(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineEventType.accountChange()", { CKSyncEngineEventType.accountChange } as @Sendable () -> CKSyncEngineEventType)
    } else {
        try обработать("CloudKit.CKSyncEngineEventType.accountChange()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineEventType.rawValue(CKSyncEngineEventType)", { $0.rawValue } as @Sendable (CKSyncEngineEventType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineEventType.rawValue(CKSyncEngineEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3426(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineEventType.init(rawValue:Int)", { CKSyncEngineEventType(rawValue: $0) } as @Sendable (Int) -> CKSyncEngineEventType?)
    } else {
        try обработать("CloudKit.CKSyncEngineEventType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineEventType.rawValue(CKSyncEngineEventType)", { $0.rawValue } as @Sendable (CKSyncEngineEventType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineEventType.rawValue(CKSyncEngineEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3429(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingDatabaseChangeType.deleteZone()", { CKSyncEnginePendingDatabaseChangeType.deleteZone } as @Sendable () -> CKSyncEnginePendingDatabaseChangeType)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingDatabaseChangeType.deleteZone()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingDatabaseChangeType.rawValue(CKSyncEnginePendingDatabaseChangeType)", { $0.rawValue } as @Sendable (CKSyncEnginePendingDatabaseChangeType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingDatabaseChangeType.rawValue(CKSyncEnginePendingDatabaseChangeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingDatabaseChangeType.init(rawValue:Int)", { CKSyncEnginePendingDatabaseChangeType(rawValue: $0) } as @Sendable (Int) -> CKSyncEnginePendingDatabaseChangeType?)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingDatabaseChangeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingDatabaseChangeType.rawValue(CKSyncEnginePendingDatabaseChangeType)", { $0.rawValue } as @Sendable (CKSyncEnginePendingDatabaseChangeType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingDatabaseChangeType.rawValue(CKSyncEnginePendingDatabaseChangeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3435(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingRecordZoneChangeType.deleteRecord()", { CKSyncEnginePendingRecordZoneChangeType.deleteRecord } as @Sendable () -> CKSyncEnginePendingRecordZoneChangeType)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingRecordZoneChangeType.deleteRecord()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingRecordZoneChangeType.rawValue(CKSyncEnginePendingRecordZoneChangeType)", { $0.rawValue } as @Sendable (CKSyncEnginePendingRecordZoneChangeType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingRecordZoneChangeType.rawValue(CKSyncEnginePendingRecordZoneChangeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3438(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingRecordZoneChangeType.init(rawValue:Int)", { CKSyncEnginePendingRecordZoneChangeType(rawValue: $0) } as @Sendable (Int) -> CKSyncEnginePendingRecordZoneChangeType?)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingRecordZoneChangeType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEnginePendingRecordZoneChangeType.rawValue(CKSyncEnginePendingRecordZoneChangeType)", { $0.rawValue } as @Sendable (CKSyncEnginePendingRecordZoneChangeType) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEnginePendingRecordZoneChangeType.rawValue(CKSyncEnginePendingRecordZoneChangeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3441(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineSyncReason.manual()", { CKSyncEngineSyncReason.manual } as @Sendable () -> CKSyncEngineSyncReason)
    } else {
        try обработать("CloudKit.CKSyncEngineSyncReason.manual()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineSyncReason.rawValue(CKSyncEngineSyncReason)", { $0.rawValue } as @Sendable (CKSyncEngineSyncReason) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineSyncReason.rawValue(CKSyncEngineSyncReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3444(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineSyncReason.init(rawValue:Int)", { CKSyncEngineSyncReason(rawValue: $0) } as @Sendable (Int) -> CKSyncEngineSyncReason?)
    } else {
        try обработать("CloudKit.CKSyncEngineSyncReason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineSyncReason.rawValue(CKSyncEngineSyncReason)", { $0.rawValue } as @Sendable (CKSyncEngineSyncReason) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineSyncReason.rawValue(CKSyncEngineSyncReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3447(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineZoneDeletionReason.deleted()", { CKSyncEngineZoneDeletionReason.deleted } as @Sendable () -> CKSyncEngineZoneDeletionReason)
    } else {
        try обработать("CloudKit.CKSyncEngineZoneDeletionReason.deleted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineZoneDeletionReason.rawValue(CKSyncEngineZoneDeletionReason)", { $0.rawValue } as @Sendable (CKSyncEngineZoneDeletionReason) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineZoneDeletionReason.rawValue(CKSyncEngineZoneDeletionReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3450(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineZoneDeletionReason.init(rawValue:Int)", { CKSyncEngineZoneDeletionReason(rawValue: $0) } as @Sendable (Int) -> CKSyncEngineZoneDeletionReason?)
    } else {
        try обработать("CloudKit.CKSyncEngineZoneDeletionReason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CloudKit.CKSyncEngineZoneDeletionReason.rawValue(CKSyncEngineZoneDeletionReason)", { $0.rawValue } as @Sendable (CKSyncEngineZoneDeletionReason) -> Int)
    } else {
        try обработать("CloudKit.CKSyncEngineZoneDeletionReason.rawValue(CKSyncEngineZoneDeletionReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
