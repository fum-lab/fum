// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CloudKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8141a23e2a1e66b0aaa25fda_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CloudKit.CKContainer.default()", "CKContainer", "{ CKContainer.`default`() } as @Sendable () -> CKContainer", { CKContainer.`default`() } as @Sendable () -> CKContainer)
        добавить("CloudKit.CKRecordZone.default()", "CKRecordZone", "{ CKRecordZone.`default`() } as @Sendable () -> CKRecordZone", { CKRecordZone.`default`() } as @Sendable () -> CKRecordZone)
    }
}
#endif
