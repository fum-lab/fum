// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import GameKit

@MainActor func примерGameKit(_ значения: inout [String: String]) {
    значения["GameKit.GKAccessPoint.Location.init(rawValue:Int)"] = String(GKAccessPoint.Location.bottomLeading.rawValue as Int)
    значения["GameKit.GKConnectionState.init(rawValue:Int)"] = String(GKConnectionState.connected.rawValue as Int)
    значения["GameKit.GKError.Code.init(rawValue:Int)"] = String(GKError.Code.apiNotAvailable.rawValue as Int)
    значения["GameKit.GKFriendsAuthorizationStatus.init(rawValue:Int)"] = String(GKFriendsAuthorizationStatus.authorized.rawValue as Int)
    значения["GameKit.GKGameActivity.State.init(rawValue:UInt)"] = String(GKGameActivity.State.active.rawValue as UInt)
    значения["GameKit.GKGameActivityPlayStyle.init(rawValue:Int)"] = String(GKGameActivityPlayStyle.asynchronous.rawValue as Int)
    значения["GameKit.GKGameCenterViewControllerState.init(rawValue:Int)"] = String(GKGameCenterViewControllerState.achievements.rawValue as Int)
    значения["GameKit.GKInviteRecipientResponse.init(rawValue:Int)"] = String(GKInviteRecipientResponse.accepted.rawValue as Int)
    значения["GameKit.GKLeaderboard.LeaderboardType.init(rawValue:Int)"] = String(GKLeaderboard.LeaderboardType.classic.rawValue as Int)
    значения["GameKit.GKLeaderboard.PlayerScope.init(rawValue:Int)"] = String(GKLeaderboard.PlayerScope.friendsOnly.rawValue as Int)
    значения["GameKit.GKLeaderboard.TimeScope.init(rawValue:Int)"] = String(GKLeaderboard.TimeScope.allTime.rawValue as Int)
    значения["GameKit.GKMatch.SendDataMode.init(rawValue:Int)"] = String(GKMatch.SendDataMode.reliable.rawValue as Int)
    значения["GameKit.GKMatchType.init(rawValue:UInt)"] = String(GKMatchType.hosted.rawValue as UInt)
    значения["GameKit.GKMatchmakingMode.init(rawValue:Int)"] = String(GKMatchmakingMode.automatchOnly.rawValue as Int)
    значения["GameKit.GKPlayer.PhotoSize.init(rawValue:Int)"] = String(GKPlayer.PhotoSize.normal.rawValue as Int)
    значения["GameKit.GKPlayerConnectionState.init(rawValue:Int)"] = String(GKPlayerConnectionState.connected.rawValue as Int)
    значения["GameKit.GKReleaseState.init(rawValue:UInt)"] = String(GKReleaseState.prereleased.rawValue as UInt)
    значения["GameKit.GKTransportType.init(rawValue:Int)"] = String(GKTransportType.reliable.rawValue as Int)
    значения["GameKit.GKTurnBasedExchangeStatus.init(rawValue:Int8)"] = String(GKTurnBasedExchangeStatus.active.rawValue as Int8)
    значения["GameKit.GKTurnBasedMatch.Outcome.init(rawValue:Int)"] = String(GKTurnBasedMatch.Outcome.customRange.rawValue as Int)
    значения["GameKit.GKTurnBasedMatch.Status.init(rawValue:Int)"] = String(GKTurnBasedMatch.Status.ended.rawValue as Int)
    значения["GameKit.GKTurnBasedParticipant.Status.init(rawValue:Int)"] = String(GKTurnBasedParticipant.Status.active.rawValue as Int)
}
