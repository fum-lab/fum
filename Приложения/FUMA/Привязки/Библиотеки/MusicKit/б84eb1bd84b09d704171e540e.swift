// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MusicKit

extension КаталогAPI {
    mutating func б84eb1bd84b09d704171e540e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MusicKit.ApplicationMusicPlayer.transition(ApplicationMusicPlayer)", "MusicPlayer.Transition", "{ $0.transition } as @MainActor @Sendable (ApplicationMusicPlayer) -> MusicPlayer.Transition", { $0.transition } as @MainActor @Sendable (ApplicationMusicPlayer) -> MusicPlayer.Transition, главныйАктор: true)
        добавитьИзменение("MusicKit.ApplicationMusicPlayer.transition(ApplicationMusicPlayer,MusicPlayer.Transition) set", "Void", "{ $0.transition = $1 } as @MainActor @Sendable (inout ApplicationMusicPlayer, MusicPlayer.Transition) -> Void", { $0.transition = $1 } as @MainActor @Sendable (inout ApplicationMusicPlayer, MusicPlayer.Transition) -> Void, главныйАктор: true)
        добавить("MusicKit.MusicPlayer.Transition.!=(MusicPlayer.Transition,MusicPlayer.Transition)", "Bool", "{ $0 != $1 } as @Sendable (MusicPlayer.Transition, MusicPlayer.Transition) -> Bool", { $0 != $1 } as @Sendable (MusicPlayer.Transition, MusicPlayer.Transition) -> Bool)
        добавить("MusicKit.MusicPlayer.Transition.==(MusicPlayer.Transition,MusicPlayer.Transition)", "Bool", "{ $0 == $1 } as @Sendable (MusicPlayer.Transition, MusicPlayer.Transition) -> Bool", { $0 == $1 } as @Sendable (MusicPlayer.Transition, MusicPlayer.Transition) -> Bool)
        добавить("MusicKit.MusicPlayer.Transition.CrossfadeOptions.!=(MusicPlayer.Transition.CrossfadeOptions,MusicPlayer.Transition.CrossfadeOptions)", "Bool", "{ $0 != $1 } as @Sendable (MusicPlayer.Transition.CrossfadeOptions, MusicPlayer.Transition.CrossfadeOptions) -> Bool", { $0 != $1 } as @Sendable (MusicPlayer.Transition.CrossfadeOptions, MusicPlayer.Transition.CrossfadeOptions) -> Bool)
        добавить("MusicKit.MusicPlayer.Transition.CrossfadeOptions.==(MusicPlayer.Transition.CrossfadeOptions,MusicPlayer.Transition.CrossfadeOptions)", "Bool", "{ $0 == $1 } as @Sendable (MusicPlayer.Transition.CrossfadeOptions, MusicPlayer.Transition.CrossfadeOptions) -> Bool", { $0 == $1 } as @Sendable (MusicPlayer.Transition.CrossfadeOptions, MusicPlayer.Transition.CrossfadeOptions) -> Bool)
        добавить("MusicKit.MusicPlayer.Transition.CrossfadeOptions.debugDescription(MusicPlayer.Transition.CrossfadeOptions)", "String", "{ $0.debugDescription } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> String", { $0.debugDescription } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> String)
        добавить("MusicKit.MusicPlayer.Transition.CrossfadeOptions.description(MusicPlayer.Transition.CrossfadeOptions)", "String", "{ $0.description } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> String", { $0.description } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> String)
        добавить("MusicKit.MusicPlayer.Transition.CrossfadeOptions.hashValue(MusicPlayer.Transition.CrossfadeOptions)", "Int", "{ $0.hashValue } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> Int", { $0.hashValue } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> Int)
        добавить("MusicKit.MusicPlayer.Transition.crossfade()", "MusicPlayer.Transition", "{ MusicPlayer.Transition.crossfade } as @Sendable () -> MusicPlayer.Transition", { MusicPlayer.Transition.crossfade } as @Sendable () -> MusicPlayer.Transition)
        добавить("MusicKit.MusicPlayer.Transition.crossfade(options:MusicPlayer.Transition.CrossfadeOptions)", "MusicPlayer.Transition", "{ MusicPlayer.Transition.crossfade(options: $0) } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> MusicPlayer.Transition", { MusicPlayer.Transition.crossfade(options: $0) } as @Sendable (MusicPlayer.Transition.CrossfadeOptions) -> MusicPlayer.Transition)
        добавить("MusicKit.MusicPlayer.Transition.debugDescription(MusicPlayer.Transition)", "String", "{ $0.debugDescription } as @Sendable (MusicPlayer.Transition) -> String", { $0.debugDescription } as @Sendable (MusicPlayer.Transition) -> String)
        добавить("MusicKit.MusicPlayer.Transition.description(MusicPlayer.Transition)", "String", "{ $0.description } as @Sendable (MusicPlayer.Transition) -> String", { $0.description } as @Sendable (MusicPlayer.Transition) -> String)
        добавить("MusicKit.MusicPlayer.Transition.hashValue(MusicPlayer.Transition)", "Int", "{ $0.hashValue } as @Sendable (MusicPlayer.Transition) -> Int", { $0.hashValue } as @Sendable (MusicPlayer.Transition) -> Int)
        добавить("MusicKit.MusicPlayer.Transition.none()", "MusicPlayer.Transition", "{ MusicPlayer.Transition.none } as @Sendable () -> MusicPlayer.Transition", { MusicPlayer.Transition.none } as @Sendable () -> MusicPlayer.Transition)
    }
}
