// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MediaPlayer

extension КаталогAPI {
    mutating func б71db9b63e4b819bd25474dfc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPMusicPlaybackState.rawAttachmentValueRepresentation(MPMusicPlaybackState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MPMusicPlaybackState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MPMusicPlaybackState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaPlayer.MPMusicRepeatMode.rawAttachmentValueRepresentation(MPMusicRepeatMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MPMusicRepeatMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MPMusicRepeatMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaPlayer.MPMusicShuffleMode.rawAttachmentValueRepresentation(MPMusicShuffleMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MPMusicShuffleMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MPMusicShuffleMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
