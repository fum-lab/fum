// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б04f99d8521543dfb806fd179_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("AVFoundation.AVFragmentedMovie.loadTrack(AVFragmentedMovie,CoreMedia.CMPersistentTrackID) async throws", "AVFragmentedMovieTrack?", "{ try await $0.loadTrack(withTrackID: $1) } as @Sendable (AVFragmentedMovie, CoreMedia.CMPersistentTrackID) async throws -> AVFragmentedMovieTrack?", { try await $0.loadTrack(withTrackID: $1) } as @Sendable (AVFragmentedMovie, CoreMedia.CMPersistentTrackID) async throws -> AVFragmentedMovieTrack?, зависимости: ["CoreMedia"])
        добавить("AVFoundation.AVMutableMovie.timescale(AVMutableMovie)", "CoreMedia.CMTimeScale", "{ $0.timescale } as @MainActor @Sendable (AVMutableMovie) -> CoreMedia.CMTimeScale", { $0.timescale } as @MainActor @Sendable (AVMutableMovie) -> CoreMedia.CMTimeScale, зависимости: ["CoreMedia"], главныйАктор: true)
        добавитьИзменение("AVFoundation.AVMutableMovie.timescale(AVMutableMovie,CoreMedia.CMTimeScale) set", "Void", "{ $0.timescale = $1 } as @MainActor @Sendable (inout AVMutableMovie, CoreMedia.CMTimeScale) -> Void", { $0.timescale = $1 } as @MainActor @Sendable (inout AVMutableMovie, CoreMedia.CMTimeScale) -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVMutableMovie.track(AVMutableMovie,CoreMedia.CMPersistentTrackID)", "AVMutableMovieTrack?", "{ $0.track(withTrackID: $1) } as @MainActor @Sendable (AVMutableMovie, CoreMedia.CMPersistentTrackID) -> AVMutableMovieTrack?", { $0.track(withTrackID: $1) } as @MainActor @Sendable (AVMutableMovie, CoreMedia.CMPersistentTrackID) -> AVMutableMovieTrack?, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVMutableMovie.unusedTrackID(AVMutableMovie)", "CoreMedia.CMPersistentTrackID", "{ $0.unusedTrackID() } as @MainActor @Sendable (AVMutableMovie) -> CoreMedia.CMPersistentTrackID", { $0.unusedTrackID() } as @MainActor @Sendable (AVMutableMovie) -> CoreMedia.CMPersistentTrackID, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVMutableMovieTrack.naturalTimeScale(AVMutableMovieTrack)", "CoreMedia.CMTimeScale", "{ $0.naturalTimeScale } as @MainActor @Sendable (AVMutableMovieTrack) -> CoreMedia.CMTimeScale", { $0.naturalTimeScale } as @MainActor @Sendable (AVMutableMovieTrack) -> CoreMedia.CMTimeScale, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVMutableMovieTrack.replaceFormatDescription(AVMutableMovieTrack,CoreMedia.CMFormatDescription,CoreMedia.CMFormatDescription)", "Void", "{ $0.replaceFormatDescription($1, with: $2) } as @MainActor @Sendable (AVMutableMovieTrack, CoreMedia.CMFormatDescription, CoreMedia.CMFormatDescription) -> Void", { $0.replaceFormatDescription($1, with: $2) } as @MainActor @Sendable (AVMutableMovieTrack, CoreMedia.CMFormatDescription, CoreMedia.CMFormatDescription) -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVMutableMovieTrack.timescale(AVMutableMovieTrack)", "CoreMedia.CMTimeScale", "{ $0.timescale } as @MainActor @Sendable (AVMutableMovieTrack) -> CoreMedia.CMTimeScale", { $0.timescale } as @MainActor @Sendable (AVMutableMovieTrack) -> CoreMedia.CMTimeScale, зависимости: ["CoreMedia"], главныйАктор: true)
        добавитьИзменение("AVFoundation.AVMutableMovieTrack.timescale(AVMutableMovieTrack,CoreMedia.CMTimeScale) set", "Void", "{ $0.timescale = $1 } as @MainActor @Sendable (inout AVMutableMovieTrack, CoreMedia.CMTimeScale) -> Void", { $0.timescale = $1 } as @MainActor @Sendable (inout AVMutableMovieTrack, CoreMedia.CMTimeScale) -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
