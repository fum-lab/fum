// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MusicKit

extension КаталогAPI {
    mutating func бacaf38e970ace5b6aa28668f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MusicKit.SystemMusicPlayer.queue(SystemMusicPlayer)", "MusicPlayer.Queue", "{ $0.queue } as @MainActor @Sendable (SystemMusicPlayer) -> MusicPlayer.Queue", { $0.queue } as @MainActor @Sendable (SystemMusicPlayer) -> MusicPlayer.Queue, главныйАктор: true)
        добавитьИзменение("MusicKit.SystemMusicPlayer.queue(SystemMusicPlayer,MusicPlayer.Queue) set", "Void", "{ $0.queue = $1 } as @MainActor @Sendable (inout SystemMusicPlayer, MusicPlayer.Queue) -> Void", { $0.queue = $1 } as @MainActor @Sendable (inout SystemMusicPlayer, MusicPlayer.Queue) -> Void, главныйАктор: true)
        добавить("MusicKit.SystemMusicPlayer.shared()", "SystemMusicPlayer", "{ SystemMusicPlayer.shared } as @MainActor @Sendable () -> SystemMusicPlayer", { SystemMusicPlayer.shared } as @MainActor @Sendable () -> SystemMusicPlayer, главныйАктор: true)
    }
}
