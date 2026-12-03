// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppTrackingTransparency
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd3905fa2cf0dd90da0037170_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.!=(ATTrackingManager.AuthorizationStatus,ATTrackingManager.AuthorizationStatus)", "Bool", "{ $0 != $1 } as @Sendable (ATTrackingManager.AuthorizationStatus, ATTrackingManager.AuthorizationStatus) -> Bool", { $0 != $1 } as @Sendable (ATTrackingManager.AuthorizationStatus, ATTrackingManager.AuthorizationStatus) -> Bool)
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.authorized()", "ATTrackingManager.AuthorizationStatus", "{ ATTrackingManager.AuthorizationStatus.authorized } as @Sendable () -> ATTrackingManager.AuthorizationStatus", { ATTrackingManager.AuthorizationStatus.authorized } as @Sendable () -> ATTrackingManager.AuthorizationStatus)
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.denied()", "ATTrackingManager.AuthorizationStatus", "{ ATTrackingManager.AuthorizationStatus.denied } as @Sendable () -> ATTrackingManager.AuthorizationStatus", { ATTrackingManager.AuthorizationStatus.denied } as @Sendable () -> ATTrackingManager.AuthorizationStatus)
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.hashValue(ATTrackingManager.AuthorizationStatus)", "Int", "{ $0.hashValue } as @Sendable (ATTrackingManager.AuthorizationStatus) -> Int", { $0.hashValue } as @Sendable (ATTrackingManager.AuthorizationStatus) -> Int)
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.init(rawValue:UInt)", "ATTrackingManager.AuthorizationStatus?", "{ ATTrackingManager.AuthorizationStatus(rawValue: $0) } as @Sendable (UInt) -> ATTrackingManager.AuthorizationStatus?", { ATTrackingManager.AuthorizationStatus(rawValue: $0) } as @Sendable (UInt) -> ATTrackingManager.AuthorizationStatus?)
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.notDetermined()", "ATTrackingManager.AuthorizationStatus", "{ ATTrackingManager.AuthorizationStatus.notDetermined } as @Sendable () -> ATTrackingManager.AuthorizationStatus", { ATTrackingManager.AuthorizationStatus.notDetermined } as @Sendable () -> ATTrackingManager.AuthorizationStatus)
        добавить("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.restricted()", "ATTrackingManager.AuthorizationStatus", "{ ATTrackingManager.AuthorizationStatus.restricted } as @Sendable () -> ATTrackingManager.AuthorizationStatus", { ATTrackingManager.AuthorizationStatus.restricted } as @Sendable () -> ATTrackingManager.AuthorizationStatus)
        добавитьОжидание("AppTrackingTransparency.ATTrackingManager.requestTrackingAuthorization() async", "ATTrackingManager.AuthorizationStatus", "{ await ATTrackingManager.requestTrackingAuthorization() } as @Sendable () async -> ATTrackingManager.AuthorizationStatus", { await ATTrackingManager.requestTrackingAuthorization() } as @Sendable () async -> ATTrackingManager.AuthorizationStatus)
        добавить("AppTrackingTransparency.ATTrackingManager.trackingAuthorizationStatus()", "ATTrackingManager.AuthorizationStatus", "{ ATTrackingManager.trackingAuthorizationStatus } as @Sendable () -> ATTrackingManager.AuthorizationStatus", { ATTrackingManager.trackingAuthorizationStatus } as @Sendable () -> ATTrackingManager.AuthorizationStatus)
    }
}
#endif
