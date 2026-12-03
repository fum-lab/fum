// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыGameKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("GameKit.GKAccessPoint.Location.rawValue(GKAccessPoint.Location)", "Int", "{ $0.rawValue } as @Sendable (GKAccessPoint.Location) -> Int", { $0.rawValue } as @Sendable (GKAccessPoint.Location) -> Int)
        добавить("GameKit.GKConnectionState.rawValue(GKConnectionState)", "Int", "{ $0.rawValue } as @Sendable (GKConnectionState) -> Int", { $0.rawValue } as @Sendable (GKConnectionState) -> Int)
        добавить("GameKit.GKError.Code.rawValue(GKError.Code)", "Int", "{ $0.rawValue } as @Sendable (GKError.Code) -> Int", { $0.rawValue } as @Sendable (GKError.Code) -> Int)
        добавить("GameKit.GKFriendsAuthorizationStatus.rawValue(GKFriendsAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (GKFriendsAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (GKFriendsAuthorizationStatus) -> Int)
        добавить("GameKit.GKGameActivity.State.rawValue(GKGameActivity.State)", "UInt", "{ $0.rawValue } as @Sendable (GKGameActivity.State) -> UInt", { $0.rawValue } as @Sendable (GKGameActivity.State) -> UInt)
        добавить("GameKit.GKGameActivityPlayStyle.rawValue(GKGameActivityPlayStyle)", "Int", "{ $0.rawValue } as @Sendable (GKGameActivityPlayStyle) -> Int", { $0.rawValue } as @Sendable (GKGameActivityPlayStyle) -> Int)
        добавить("GameKit.GKGameCenterViewControllerState.rawValue(GKGameCenterViewControllerState)", "Int", "{ $0.rawValue } as @Sendable (GKGameCenterViewControllerState) -> Int", { $0.rawValue } as @Sendable (GKGameCenterViewControllerState) -> Int)
        добавить("GameKit.GKInviteRecipientResponse.rawValue(GKInviteRecipientResponse)", "Int", "{ $0.rawValue } as @Sendable (GKInviteRecipientResponse) -> Int", { $0.rawValue } as @Sendable (GKInviteRecipientResponse) -> Int)
        добавить("GameKit.GKLeaderboard.LeaderboardType.rawValue(GKLeaderboard.LeaderboardType)", "Int", "{ $0.rawValue } as @Sendable (GKLeaderboard.LeaderboardType) -> Int", { $0.rawValue } as @Sendable (GKLeaderboard.LeaderboardType) -> Int)
        добавить("GameKit.GKLeaderboard.PlayerScope.rawValue(GKLeaderboard.PlayerScope)", "Int", "{ $0.rawValue } as @Sendable (GKLeaderboard.PlayerScope) -> Int", { $0.rawValue } as @Sendable (GKLeaderboard.PlayerScope) -> Int)
        добавить("GameKit.GKLeaderboard.TimeScope.rawValue(GKLeaderboard.TimeScope)", "Int", "{ $0.rawValue } as @Sendable (GKLeaderboard.TimeScope) -> Int", { $0.rawValue } as @Sendable (GKLeaderboard.TimeScope) -> Int)
        добавить("GameKit.GKMatch.SendDataMode.rawValue(GKMatch.SendDataMode)", "Int", "{ $0.rawValue } as @Sendable (GKMatch.SendDataMode) -> Int", { $0.rawValue } as @Sendable (GKMatch.SendDataMode) -> Int)
        добавить("GameKit.GKMatchType.rawValue(GKMatchType)", "UInt", "{ $0.rawValue } as @Sendable (GKMatchType) -> UInt", { $0.rawValue } as @Sendable (GKMatchType) -> UInt)
        добавить("GameKit.GKMatchmakingMode.rawValue(GKMatchmakingMode)", "Int", "{ $0.rawValue } as @Sendable (GKMatchmakingMode) -> Int", { $0.rawValue } as @Sendable (GKMatchmakingMode) -> Int)
        добавить("GameKit.GKPlayer.PhotoSize.rawValue(GKPlayer.PhotoSize)", "Int", "{ $0.rawValue } as @Sendable (GKPlayer.PhotoSize) -> Int", { $0.rawValue } as @Sendable (GKPlayer.PhotoSize) -> Int)
        добавить("GameKit.GKPlayerConnectionState.rawValue(GKPlayerConnectionState)", "Int", "{ $0.rawValue } as @Sendable (GKPlayerConnectionState) -> Int", { $0.rawValue } as @Sendable (GKPlayerConnectionState) -> Int)
        добавить("GameKit.GKReleaseState.rawValue(GKReleaseState)", "UInt", "{ $0.rawValue } as @Sendable (GKReleaseState) -> UInt", { $0.rawValue } as @Sendable (GKReleaseState) -> UInt)
        добавить("GameKit.GKTransportType.rawValue(GKTransportType)", "Int", "{ $0.rawValue } as @Sendable (GKTransportType) -> Int", { $0.rawValue } as @Sendable (GKTransportType) -> Int)
        добавить("GameKit.GKTurnBasedExchangeStatus.rawValue(GKTurnBasedExchangeStatus)", "Int8", "{ $0.rawValue } as @Sendable (GKTurnBasedExchangeStatus) -> Int8", { $0.rawValue } as @Sendable (GKTurnBasedExchangeStatus) -> Int8)
        добавить("GameKit.GKTurnBasedMatch.Outcome.rawValue(GKTurnBasedMatch.Outcome)", "Int", "{ $0.rawValue } as @Sendable (GKTurnBasedMatch.Outcome) -> Int", { $0.rawValue } as @Sendable (GKTurnBasedMatch.Outcome) -> Int)
        добавить("GameKit.GKTurnBasedMatch.Status.rawValue(GKTurnBasedMatch.Status)", "Int", "{ $0.rawValue } as @Sendable (GKTurnBasedMatch.Status) -> Int", { $0.rawValue } as @Sendable (GKTurnBasedMatch.Status) -> Int)
        добавить("GameKit.GKTurnBasedParticipant.Status.rawValue(GKTurnBasedParticipant.Status)", "Int", "{ $0.rawValue } as @Sendable (GKTurnBasedParticipant.Status) -> Int", { $0.rawValue } as @Sendable (GKTurnBasedParticipant.Status) -> Int)
    }
}
#endif
