// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaPlayer

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMediaPlayer() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MediaPlayer.MPChangeLanguageOptionSetting.rawValue(MPChangeLanguageOptionSetting)", "Int", "{ $0.rawValue } as @Sendable (MPChangeLanguageOptionSetting) -> Int", { $0.rawValue } as @Sendable (MPChangeLanguageOptionSetting) -> Int)
        добавить("MediaPlayer.MPError.Code.rawValue(MPError.Code)", "Int", "{ $0.rawValue } as @Sendable (MPError.Code) -> Int", { $0.rawValue } as @Sendable (MPError.Code) -> Int)
        добавить("MediaPlayer.MPMediaType.rawValue(MPMediaType)", "UInt", "{ $0.rawValue } as @Sendable (MPMediaType) -> UInt", { $0.rawValue } as @Sendable (MPMediaType) -> UInt)
        добавить("MediaPlayer.MPNowPlayingInfoLanguageOptionType.rawValue(MPNowPlayingInfoLanguageOptionType)", "UInt", "{ $0.rawValue } as @Sendable (MPNowPlayingInfoLanguageOptionType) -> UInt", { $0.rawValue } as @Sendable (MPNowPlayingInfoLanguageOptionType) -> UInt)
        добавить("MediaPlayer.MPNowPlayingInfoMediaType.rawValue(MPNowPlayingInfoMediaType)", "UInt", "{ $0.rawValue } as @Sendable (MPNowPlayingInfoMediaType) -> UInt", { $0.rawValue } as @Sendable (MPNowPlayingInfoMediaType) -> UInt)
        добавить("MediaPlayer.MPNowPlayingPlaybackState.rawValue(MPNowPlayingPlaybackState)", "UInt", "{ $0.rawValue } as @Sendable (MPNowPlayingPlaybackState) -> UInt", { $0.rawValue } as @Sendable (MPNowPlayingPlaybackState) -> UInt)
        добавить("MediaPlayer.MPRemoteCommandHandlerStatus.rawValue(MPRemoteCommandHandlerStatus)", "Int", "{ $0.rawValue } as @Sendable (MPRemoteCommandHandlerStatus) -> Int", { $0.rawValue } as @Sendable (MPRemoteCommandHandlerStatus) -> Int)
        добавить("MediaPlayer.MPRepeatType.rawValue(MPRepeatType)", "Int", "{ $0.rawValue } as @Sendable (MPRepeatType) -> Int", { $0.rawValue } as @Sendable (MPRepeatType) -> Int)
        добавить("MediaPlayer.MPSeekCommandEventType.rawValue(MPSeekCommandEventType)", "UInt", "{ $0.rawValue } as @Sendable (MPSeekCommandEventType) -> UInt", { $0.rawValue } as @Sendable (MPSeekCommandEventType) -> UInt)
        добавить("MediaPlayer.MPShuffleType.rawValue(MPShuffleType)", "Int", "{ $0.rawValue } as @Sendable (MPShuffleType) -> Int", { $0.rawValue } as @Sendable (MPShuffleType) -> Int)
    }
}
#endif
