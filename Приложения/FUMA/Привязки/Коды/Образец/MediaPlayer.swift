// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MediaPlayer

@MainActor func примерMediaPlayer(_ значения: inout [String: String]) {
    значения["MediaPlayer.MPChangeLanguageOptionSetting.init(rawValue:Int)"] = String(MPChangeLanguageOptionSetting.none.rawValue as Int)
    значения["MediaPlayer.MPError.Code.init(rawValue:Int)"] = String(MPError.Code.cancelled.rawValue as Int)
    значения["MediaPlayer.MPMediaType.init(rawValue:UInt)"] = String(MPMediaType.any.rawValue as UInt)
    значения["MediaPlayer.MPNowPlayingInfoLanguageOptionType.init(rawValue:UInt)"] = String(MPNowPlayingInfoLanguageOptionType.audible.rawValue as UInt)
    значения["MediaPlayer.MPNowPlayingInfoMediaType.init(rawValue:UInt)"] = String(MPNowPlayingInfoMediaType.audio.rawValue as UInt)
    значения["MediaPlayer.MPNowPlayingPlaybackState.init(rawValue:UInt)"] = String(MPNowPlayingPlaybackState.interrupted.rawValue as UInt)
    значения["MediaPlayer.MPRemoteCommandHandlerStatus.init(rawValue:Int)"] = String(MPRemoteCommandHandlerStatus.commandFailed.rawValue as Int)
    значения["MediaPlayer.MPRepeatType.init(rawValue:Int)"] = String(MPRepeatType.all.rawValue as Int)
    значения["MediaPlayer.MPSeekCommandEventType.init(rawValue:UInt)"] = String(MPSeekCommandEventType.beginSeeking.rawValue as UInt)
    значения["MediaPlayer.MPShuffleType.init(rawValue:Int)"] = String(MPShuffleType.collections.rawValue as Int)
}
