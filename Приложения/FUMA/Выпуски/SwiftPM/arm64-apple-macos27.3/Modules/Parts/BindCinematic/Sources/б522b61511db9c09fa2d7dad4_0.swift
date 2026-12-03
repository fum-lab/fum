// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Cinematic
import CoreMedia
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б522b61511db9c09fa2d7dad4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Cinematic.CNAssetInfo.sampleDataTrackIDs(CNAssetInfo)", "[CoreMedia.CMPersistentTrackID]", "{ $0.sampleDataTrackIDs } as @MainActor @Sendable (CNAssetInfo) -> [CoreMedia.CMPersistentTrackID]", { $0.sampleDataTrackIDs } as @MainActor @Sendable (CNAssetInfo) -> [CoreMedia.CMPersistentTrackID], зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("Cinematic.CNAssetInfo.videoCompositionTrackIDs(CNAssetInfo)", "[CoreMedia.CMPersistentTrackID]", "{ $0.videoCompositionTrackIDs } as @MainActor @Sendable (CNAssetInfo) -> [CoreMedia.CMPersistentTrackID]", { $0.videoCompositionTrackIDs } as @MainActor @Sendable (CNAssetInfo) -> [CoreMedia.CMPersistentTrackID], зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("Cinematic.CNRenderingSession.FrameAttributes.init(sampleBuffer:CoreMedia.CMSampleBuffer,sessionAttributes:CNRenderingSession.Attributes)", "CNRenderingSession.FrameAttributes?", "{ CNRenderingSession.FrameAttributes(sampleBuffer: $0, sessionAttributes: $1) } as @MainActor @Sendable (CoreMedia.CMSampleBuffer, CNRenderingSession.Attributes) -> CNRenderingSession.FrameAttributes?", { CNRenderingSession.FrameAttributes(sampleBuffer: $0, sessionAttributes: $1) } as @MainActor @Sendable (CoreMedia.CMSampleBuffer, CNRenderingSession.Attributes) -> CNRenderingSession.FrameAttributes?, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
