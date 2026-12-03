// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Cinematic
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б863147c7b0a8f14d2f8095df_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Cinematic.CNAssetInfo.allCinematicTracks(CNAssetInfo)", "[AVFoundation.AVAssetTrack]", "{ $0.allCinematicTracks } as @MainActor @Sendable (CNAssetInfo) -> [AVFoundation.AVAssetTrack]", { $0.allCinematicTracks } as @MainActor @Sendable (CNAssetInfo) -> [AVFoundation.AVAssetTrack], зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.asset(CNAssetInfo)", "AVFoundation.AVAsset", "{ $0.asset } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAsset", { $0.asset } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAsset, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.cinematicDisparityTrack(CNAssetInfo)", "AVFoundation.AVAssetTrack", "{ $0.cinematicDisparityTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack", { $0.cinematicDisparityTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.cinematicMetadataTrack(CNAssetInfo)", "AVFoundation.AVAssetTrack", "{ $0.cinematicMetadataTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack", { $0.cinematicMetadataTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.cinematicVideoTrack(CNAssetInfo)", "AVFoundation.AVAssetTrack", "{ $0.cinematicVideoTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack", { $0.cinematicVideoTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.frameTimingTrack(CNAssetInfo)", "AVFoundation.AVAssetTrack", "{ $0.frameTimingTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack", { $0.frameTimingTrack } as @MainActor @Sendable (CNAssetInfo) -> AVFoundation.AVAssetTrack, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.videoCompositionTracks(CNAssetInfo)", "[AVFoundation.AVAssetTrack]", "{ $0.videoCompositionTracks } as @MainActor @Sendable (CNAssetInfo) -> [AVFoundation.AVAssetTrack]", { $0.videoCompositionTracks } as @MainActor @Sendable (CNAssetInfo) -> [AVFoundation.AVAssetTrack], зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNAssetSpatialAudioInfo.defaultSpatialAudioTrack(CNAssetSpatialAudioInfo)", "AVFoundation.AVAssetTrack", "{ $0.defaultSpatialAudioTrack } as @MainActor @Sendable (CNAssetSpatialAudioInfo) -> AVFoundation.AVAssetTrack", { $0.defaultSpatialAudioTrack } as @MainActor @Sendable (CNAssetSpatialAudioInfo) -> AVFoundation.AVAssetTrack, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Cinematic.CNRenderingSession.FrameAttributes.init(timedMetadataGroup:AVFoundation.AVTimedMetadataGroup,sessionAttributes:CNRenderingSession.Attributes)", "CNRenderingSession.FrameAttributes?", "{ CNRenderingSession.FrameAttributes(timedMetadataGroup: $0, sessionAttributes: $1) } as @MainActor @Sendable (AVFoundation.AVTimedMetadataGroup, CNRenderingSession.Attributes) -> CNRenderingSession.FrameAttributes?", { CNRenderingSession.FrameAttributes(timedMetadataGroup: $0, sessionAttributes: $1) } as @MainActor @Sendable (AVFoundation.AVTimedMetadataGroup, CNRenderingSession.Attributes) -> CNRenderingSession.FrameAttributes?, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
