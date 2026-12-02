// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import MediaPlayer

extension КаталогAPI {
    mutating func бde17c034c6314e09fc308461() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPNowPlayingSession.addPlayer(MPNowPlayingSession,AVFoundation.AVPlayer)", "Void", "{ $0.addPlayer($1) } as @MainActor @Sendable (MPNowPlayingSession, AVFoundation.AVPlayer) -> Void", { $0.addPlayer($1) } as @MainActor @Sendable (MPNowPlayingSession, AVFoundation.AVPlayer) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("MediaPlayer.MPNowPlayingSession.init(players:[AVFoundation.AVPlayer])", "MPNowPlayingSession", "{ MPNowPlayingSession(players: $0) } as @MainActor @Sendable ([AVFoundation.AVPlayer]) -> MPNowPlayingSession", { MPNowPlayingSession(players: $0) } as @MainActor @Sendable ([AVFoundation.AVPlayer]) -> MPNowPlayingSession, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("MediaPlayer.MPNowPlayingSession.players(MPNowPlayingSession)", "[AVFoundation.AVPlayer]", "{ $0.players } as @MainActor @Sendable (MPNowPlayingSession) -> [AVFoundation.AVPlayer]", { $0.players } as @MainActor @Sendable (MPNowPlayingSession) -> [AVFoundation.AVPlayer], зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("MediaPlayer.MPNowPlayingSession.removePlayer(MPNowPlayingSession,AVFoundation.AVPlayer)", "Void", "{ $0.removePlayer($1) } as @MainActor @Sendable (MPNowPlayingSession, AVFoundation.AVPlayer) -> Void", { $0.removePlayer($1) } as @MainActor @Sendable (MPNowPlayingSession, AVFoundation.AVPlayer) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
