// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import NetworkExtension

extension КаталогAPI {
    mutating func б8f2a91d6c58586c20f7aaf40() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NEAppPushManager.matchEthernet(NEAppPushManager)", "Bool", "{ $0.matchEthernet } as @MainActor @Sendable (NEAppPushManager) -> Bool", { $0.matchEthernet } as @MainActor @Sendable (NEAppPushManager) -> Bool, главныйАктор: true)
        добавитьИзменение("NetworkExtension.NEAppPushManager.matchEthernet(NEAppPushManager,Bool) set", "Void", "{ $0.matchEthernet = $1 } as @MainActor @Sendable (inout NEAppPushManager, Bool) -> Void", { $0.matchEthernet = $1 } as @MainActor @Sendable (inout NEAppPushManager, Bool) -> Void, главныйАктор: true)
        добавить("NetworkExtension.NEAppPushManager.matchMissionCriticalService(NEAppPushManager)", "Bool", "{ $0.matchMissionCriticalService } as @MainActor @Sendable (NEAppPushManager) -> Bool", { $0.matchMissionCriticalService } as @MainActor @Sendable (NEAppPushManager) -> Bool, главныйАктор: true)
        добавитьИзменение("NetworkExtension.NEAppPushManager.matchMissionCriticalService(NEAppPushManager,Bool) set", "Void", "{ $0.matchMissionCriticalService = $1 } as @MainActor @Sendable (inout NEAppPushManager, Bool) -> Void", { $0.matchMissionCriticalService = $1 } as @MainActor @Sendable (inout NEAppPushManager, Bool) -> Void, главныйАктор: true)
        добавить("NetworkExtension.NEAppPushProvider.unmatchEthernet(NEAppPushProvider)", "Void", "{ $0.unmatchEthernet() } as @MainActor @Sendable (NEAppPushProvider) -> Void", { $0.unmatchEthernet() } as @MainActor @Sendable (NEAppPushProvider) -> Void, главныйАктор: true)
    }
}
