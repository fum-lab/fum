// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import PaperKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б81eb1e559e59cad688948ca7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PaperKit.FeatureSet.ContentVersion.rawAttachmentValueRepresentation(FeatureSet.ContentVersion)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FeatureSet.ContentVersion) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FeatureSet.ContentVersion) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("PaperKit.FeatureSet.LineMarkerPositions.rawAttachmentValueRepresentation(FeatureSet.LineMarkerPositions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FeatureSet.LineMarkerPositions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FeatureSet.LineMarkerPositions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("PaperKit.MarkupAutoresizing.rawAttachmentValueRepresentation(MarkupAutoresizing)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MarkupAutoresizing) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MarkupAutoresizing) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("PaperKit.MarkupInteractions.rawAttachmentValueRepresentation(MarkupInteractions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MarkupInteractions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MarkupInteractions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("PaperKit.MarkupOrderedSet.ElementID.rawAttachmentValueRepresentation(MarkupOrderedSet.ElementID)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MarkupOrderedSet.ElementID) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MarkupOrderedSet.ElementID) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("PaperKit.PaperMarkupViewController.ScrollConfiguration.Axis.rawAttachmentValueRepresentation(PaperMarkupViewController.ScrollConfiguration.Axis)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PaperMarkupViewController.ScrollConfiguration.Axis) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PaperMarkupViewController.ScrollConfiguration.Axis) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
