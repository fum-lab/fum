// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaPlayer

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd9dab15b03350d52743be034_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPMediaItemArtwork.imageCropRect(MPMediaItemArtwork)", "CGRect", "{ $0.imageCropRect } as @MainActor @Sendable (MPMediaItemArtwork) -> CGRect", { $0.imageCropRect } as @MainActor @Sendable (MPMediaItemArtwork) -> CGRect, главныйАктор: true)
        добавить("MediaPlayer.MPNowPlayingInfoCenter.default()", "MPNowPlayingInfoCenter", "{ MPNowPlayingInfoCenter.`default`() } as @MainActor @Sendable () -> MPNowPlayingInfoCenter", { MPNowPlayingInfoCenter.`default`() } as @MainActor @Sendable () -> MPNowPlayingInfoCenter, главныйАктор: true)
    }
}
#endif
