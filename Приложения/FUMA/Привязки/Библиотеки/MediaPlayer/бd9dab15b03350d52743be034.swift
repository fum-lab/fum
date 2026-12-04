// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaPlayer

extension КаталогAPI {
    mutating func бd9dab15b03350d52743be034() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPMediaItemArtwork.imageCropRect(MPMediaItemArtwork)", "CGRect", "{ $0.imageCropRect } as @MainActor @Sendable (MPMediaItemArtwork) -> CGRect", { $0.imageCropRect } as @MainActor @Sendable (MPMediaItemArtwork) -> CGRect, главныйАктор: true)
        добавить("MediaPlayer.MPNowPlayingInfoCenter.default()", "MPNowPlayingInfoCenter", "{ MPNowPlayingInfoCenter.`default`() } as @MainActor @Sendable () -> MPNowPlayingInfoCenter", { MPNowPlayingInfoCenter.`default`() } as @MainActor @Sendable () -> MPNowPlayingInfoCenter, главныйАктор: true)
    }
}
