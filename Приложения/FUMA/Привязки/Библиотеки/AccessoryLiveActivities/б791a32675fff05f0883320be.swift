// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AccessoryLiveActivities
import Foundation

extension КаталогAPI {
    mutating func б791a32675fff05f0883320be() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.!=(AccessoryAuthorizationResult,AccessoryAuthorizationResult)", "Bool", "{ $0 != $1 } as @Sendable (AccessoryAuthorizationResult, AccessoryAuthorizationResult) -> Bool", { $0 != $1 } as @Sendable (AccessoryAuthorizationResult, AccessoryAuthorizationResult) -> Bool)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.==(AccessoryAuthorizationResult,AccessoryAuthorizationResult)", "Bool", "{ $0 == $1 } as @Sendable (AccessoryAuthorizationResult, AccessoryAuthorizationResult) -> Bool", { $0 == $1 } as @Sendable (AccessoryAuthorizationResult, AccessoryAuthorizationResult) -> Bool)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.allCases()", "[AccessoryAuthorizationResult]", "{ AccessoryAuthorizationResult.allCases } as @Sendable () -> [AccessoryAuthorizationResult]", { AccessoryAuthorizationResult.allCases } as @Sendable () -> [AccessoryAuthorizationResult])
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.allow()", "AccessoryAuthorizationResult", "{ AccessoryAuthorizationResult.allow } as @Sendable () -> AccessoryAuthorizationResult", { AccessoryAuthorizationResult.allow } as @Sendable () -> AccessoryAuthorizationResult)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.deny()", "AccessoryAuthorizationResult", "{ AccessoryAuthorizationResult.deny } as @Sendable () -> AccessoryAuthorizationResult", { AccessoryAuthorizationResult.deny } as @Sendable () -> AccessoryAuthorizationResult)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.description(AccessoryAuthorizationResult)", "String", "{ $0.description } as @Sendable (AccessoryAuthorizationResult) -> String", { $0.description } as @Sendable (AccessoryAuthorizationResult) -> String)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.hashValue(AccessoryAuthorizationResult)", "Int", "{ $0.hashValue } as @Sendable (AccessoryAuthorizationResult) -> Int", { $0.hashValue } as @Sendable (AccessoryAuthorizationResult) -> Int)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.limited()", "AccessoryAuthorizationResult", "{ AccessoryAuthorizationResult.limited } as @Sendable () -> AccessoryAuthorizationResult", { AccessoryAuthorizationResult.limited } as @Sendable () -> AccessoryAuthorizationResult)
        добавить("AccessoryLiveActivities.AccessoryAuthorizationResult.undetermined()", "AccessoryAuthorizationResult", "{ AccessoryAuthorizationResult.undetermined } as @Sendable () -> AccessoryAuthorizationResult", { AccessoryAuthorizationResult.undetermined } as @Sendable () -> AccessoryAuthorizationResult)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.Content.AlertMessage.body(AccessoryLiveActivity.Content.AlertMessage)", "String", "{ $0.body } as @Sendable (AccessoryLiveActivity.Content.AlertMessage) -> String", { $0.body } as @Sendable (AccessoryLiveActivity.Content.AlertMessage) -> String)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.Content.AlertMessage.title(AccessoryLiveActivity.Content.AlertMessage)", "String", "{ $0.title } as @Sendable (AccessoryLiveActivity.Content.AlertMessage) -> String", { $0.title } as @Sendable (AccessoryLiveActivity.Content.AlertMessage) -> String)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.Content.alert(AccessoryLiveActivity.Content)", "AccessoryLiveActivity.Content.AlertMessage?", "{ $0.alert } as @Sendable (AccessoryLiveActivity.Content) -> AccessoryLiveActivity.Content.AlertMessage?", { $0.alert } as @Sendable (AccessoryLiveActivity.Content) -> AccessoryLiveActivity.Content.AlertMessage?)
        добавитьОжидание("AccessoryLiveActivities.AccessoryLiveActivity.IconFile.url(AccessoryLiveActivity.IconFile) async throws", "Foundation.URL", "{ try await $0.url } as @Sendable (AccessoryLiveActivity.IconFile) async throws -> Foundation.URL", { try await $0.url } as @Sendable (AccessoryLiveActivity.IconFile) async throws -> Foundation.URL)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.activityIdentifier(AccessoryLiveActivity)", "String", "{ $0.activityIdentifier } as @Sendable (AccessoryLiveActivity) -> String", { $0.activityIdentifier } as @Sendable (AccessoryLiveActivity) -> String)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.content(AccessoryLiveActivity)", "AccessoryLiveActivity.Content?", "{ $0.content } as @Sendable (AccessoryLiveActivity) -> AccessoryLiveActivity.Content?", { $0.content } as @Sendable (AccessoryLiveActivity) -> AccessoryLiveActivity.Content?)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.sourceBundleIcon(AccessoryLiveActivity)", "AccessoryLiveActivity.IconFile?", "{ $0.sourceBundleIcon } as @Sendable (AccessoryLiveActivity) -> AccessoryLiveActivity.IconFile?", { $0.sourceBundleIcon } as @Sendable (AccessoryLiveActivity) -> AccessoryLiveActivity.IconFile?)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.sourceBundleIdentifier(AccessoryLiveActivity)", "String", "{ $0.sourceBundleIdentifier } as @Sendable (AccessoryLiveActivity) -> String", { $0.sourceBundleIdentifier } as @Sendable (AccessoryLiveActivity) -> String)
        добавить("AccessoryLiveActivities.AccessoryLiveActivity.sourceBundleName(AccessoryLiveActivity)", "String", "{ $0.sourceBundleName } as @Sendable (AccessoryLiveActivity) -> String", { $0.sourceBundleName } as @Sendable (AccessoryLiveActivity) -> String)
        добавитьОжидание("AccessoryLiveActivities.LiveActivityForwarding.Session.liveActivities(LiveActivityForwarding.Session) async throws", "[AccessoryLiveActivity]", "{ try await $0.liveActivities } as @Sendable (LiveActivityForwarding.Session) async throws -> [AccessoryLiveActivity]", { try await $0.liveActivities } as @Sendable (LiveActivityForwarding.Session) async throws -> [AccessoryLiveActivity])
        добавить("AccessoryLiveActivities.LiveActivityForwarding.Session.sessionID(LiveActivityForwarding.Session)", "Foundation.UUID", "{ $0.sessionID } as @Sendable (LiveActivityForwarding.Session) -> Foundation.UUID", { $0.sessionID } as @Sendable (LiveActivityForwarding.Session) -> Foundation.UUID)
        добавить("AccessoryLiveActivities.LiveActivityForwarding.featureID()", "String", "{ LiveActivityForwarding.featureID } as @Sendable () -> String", { LiveActivityForwarding.featureID } as @Sendable () -> String)
        добавить("AccessoryLiveActivities.LiveActivityForwarding.id(LiveActivityForwarding)", "String", "{ $0.id } as @Sendable (LiveActivityForwarding) -> String", { $0.id } as @Sendable (LiveActivityForwarding) -> String)
    }
}
