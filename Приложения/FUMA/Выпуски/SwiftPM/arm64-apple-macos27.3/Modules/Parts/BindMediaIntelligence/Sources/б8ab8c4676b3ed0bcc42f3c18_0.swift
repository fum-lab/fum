// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MediaIntelligence

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8ab8c4676b3ed0bcc42f3c18_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaIntelligence.FaceGroupAnalyzer.Entity.ID.rawAttachmentValueRepresentation(FaceGroupAnalyzer.Entity.ID)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FaceGroupAnalyzer.Entity.ID) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FaceGroupAnalyzer.Entity.ID) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaIntelligence.FaceGroupAnalyzer.Face.ID.rawAttachmentValueRepresentation(FaceGroupAnalyzer.Face.ID)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FaceGroupAnalyzer.Face.ID) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FaceGroupAnalyzer.Face.ID) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaIntelligence.FaceGroupAnalyzer.State.rawAttachmentValueRepresentation(FaceGroupAnalyzer.State)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FaceGroupAnalyzer.State) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FaceGroupAnalyzer.State) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaIntelligence.MediaIntelligenceImageAsset.ID.rawAttachmentValueRepresentation(MediaIntelligenceImageAsset.ID)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MediaIntelligenceImageAsset.ID) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MediaIntelligenceImageAsset.ID) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaIntelligence.MediaIntelligenceVideoAsset.ID.rawAttachmentValueRepresentation(MediaIntelligenceVideoAsset.ID)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MediaIntelligenceVideoAsset.ID) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MediaIntelligenceVideoAsset.ID) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
