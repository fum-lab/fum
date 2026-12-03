// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8c96bd6026c5c0e2b6a6bd8e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("GameKit.GKLocalPlayer.deleteSavedGames(GKLocalPlayer,String) async throws", "Void", "{ try await $0.deleteSavedGames(withName: $1) } as @MainActor @Sendable (GKLocalPlayer, String) async throws -> Void", { try await $0.deleteSavedGames(withName: $1) } as @MainActor @Sendable (GKLocalPlayer, String) async throws -> Void, главныйАктор: true)
        добавитьОжидание("GameKit.GKLocalPlayer.fetchSavedGames(GKLocalPlayer) async throws", "[GKSavedGame]", "{ try await $0.fetchSavedGames() } as @MainActor @Sendable (GKLocalPlayer) async throws -> [GKSavedGame]", { try await $0.fetchSavedGames() } as @MainActor @Sendable (GKLocalPlayer) async throws -> [GKSavedGame], главныйАктор: true)
        добавить("GameKit.GKLocalPlayer.isPresentingFriendRequestViewController(GKLocalPlayer)", "Bool", "{ $0.isPresentingFriendRequestViewController } as @MainActor @Sendable (GKLocalPlayer) -> Bool", { $0.isPresentingFriendRequestViewController } as @MainActor @Sendable (GKLocalPlayer) -> Bool, главныйАктор: true)
        добавитьОжидание("GameKit.GKLocalPlayer.resolveConflictingSavedGames(GKLocalPlayer,[GKSavedGame],Foundation.Data) async throws", "[GKSavedGame]", "{ try await $0.resolveConflictingSavedGames($1, with: $2) } as @MainActor @Sendable (GKLocalPlayer, [GKSavedGame], Foundation.Data) async throws -> [GKSavedGame]", { try await $0.resolveConflictingSavedGames($1, with: $2) } as @MainActor @Sendable (GKLocalPlayer, [GKSavedGame], Foundation.Data) async throws -> [GKSavedGame], главныйАктор: true)
        добавитьОжидание("GameKit.GKLocalPlayer.saveGameData(GKLocalPlayer,Foundation.Data,String) async throws", "GKSavedGame", "{ try await $0.saveGameData($1, withName: $2) } as @MainActor @Sendable (GKLocalPlayer, Foundation.Data, String) async throws -> GKSavedGame", { try await $0.saveGameData($1, withName: $2) } as @MainActor @Sendable (GKLocalPlayer, Foundation.Data, String) async throws -> GKSavedGame, главныйАктор: true)
        добавить("GameKit.GKMatchmaker.stopGroupActivity(GKMatchmaker)", "Void", "{ $0.stopGroupActivity() } as @MainActor @Sendable (GKMatchmaker) -> Void", { $0.stopGroupActivity() } as @MainActor @Sendable (GKMatchmaker) -> Void, главныйАктор: true)
        добавить("GameKit.GKSavedGame.deviceName(GKSavedGame)", "String?", "{ $0.deviceName } as @MainActor @Sendable (GKSavedGame) -> String?", { $0.deviceName } as @MainActor @Sendable (GKSavedGame) -> String?, главныйАктор: true)
        добавитьОжидание("GameKit.GKSavedGame.loadData(GKSavedGame) async throws", "Foundation.Data", "{ try await $0.loadData() } as @MainActor @Sendable (GKSavedGame) async throws -> Foundation.Data", { try await $0.loadData() } as @MainActor @Sendable (GKSavedGame) async throws -> Foundation.Data, главныйАктор: true)
        добавить("GameKit.GKSavedGame.modificationDate(GKSavedGame)", "Foundation.Date?", "{ $0.modificationDate } as @MainActor @Sendable (GKSavedGame) -> Foundation.Date?", { $0.modificationDate } as @MainActor @Sendable (GKSavedGame) -> Foundation.Date?, главныйАктор: true)
        добавить("GameKit.GKSavedGame.name(GKSavedGame)", "String?", "{ $0.name } as @MainActor @Sendable (GKSavedGame) -> String?", { $0.name } as @MainActor @Sendable (GKSavedGame) -> String?, главныйАктор: true)
    }
}
#endif
