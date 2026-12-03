// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б510991d02d972ddecc0d44f1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("GameKit.GKAccessPoint.trigger(GKAccessPoint,GKGameActivity) async", "Void", "{ await $0.trigger(gameActivity: $1) } as @Sendable (GKAccessPoint, GKGameActivity) async -> Void", { await $0.trigger(gameActivity: $1) } as @Sendable (GKAccessPoint, GKGameActivity) async -> Void)
        добавитьОжидание("GameKit.GKAccessPoint.trigger(GKAccessPoint,challengeDefinitionID:String) async", "Void", "{ await $0.trigger(challengeDefinitionID: $1) } as @Sendable (GKAccessPoint, String) async -> Void", { await $0.trigger(challengeDefinitionID: $1) } as @Sendable (GKAccessPoint, String) async -> Void)
        добавитьОжидание("GameKit.GKAccessPoint.trigger(GKAccessPoint,gameActivityDefinitionID:String) async", "Void", "{ await $0.trigger(gameActivityDefinitionID: $1) } as @Sendable (GKAccessPoint, String) async -> Void", { await $0.trigger(gameActivityDefinitionID: $1) } as @Sendable (GKAccessPoint, String) async -> Void)
        добавитьОжидание("GameKit.GKAccessPoint.triggerForArcade(GKAccessPoint) async", "Void", "{ await $0.triggerForArcade() } as @Sendable (GKAccessPoint) async -> Void", { await $0.triggerForArcade() } as @Sendable (GKAccessPoint) async -> Void)
        добавитьОжидание("GameKit.GKAccessPoint.triggerForChallenges(GKAccessPoint) async", "Void", "{ await $0.triggerForChallenges() } as @Sendable (GKAccessPoint) async -> Void", { await $0.triggerForChallenges() } as @Sendable (GKAccessPoint) async -> Void)
        добавитьОжидание("GameKit.GKAccessPoint.triggerForFriending(GKAccessPoint) async", "Void", "{ await $0.triggerForFriending() } as @Sendable (GKAccessPoint) async -> Void", { await $0.triggerForFriending() } as @Sendable (GKAccessPoint) async -> Void)
        добавитьОжидание("GameKit.GKAccessPoint.triggerForPlayTogether(GKAccessPoint) async", "Void", "{ await $0.triggerForPlayTogether() } as @Sendable (GKAccessPoint) async -> Void", { await $0.triggerForPlayTogether() } as @Sendable (GKAccessPoint) async -> Void)
    }
}
#endif
