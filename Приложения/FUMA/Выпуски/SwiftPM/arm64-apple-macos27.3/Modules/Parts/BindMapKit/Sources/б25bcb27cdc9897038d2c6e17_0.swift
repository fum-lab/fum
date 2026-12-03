// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MapKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б25bcb27cdc9897038d2c6e17_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKAnnotationView.DragState.rawAttachmentValueRepresentation(MKAnnotationView.DragState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MKAnnotationView.DragState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MKAnnotationView.DragState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MapKit.MKLookAroundBadgePosition.rawAttachmentValueRepresentation(MKLookAroundBadgePosition)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MKLookAroundBadgePosition) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MKLookAroundBadgePosition) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MapKit.MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle.rawAttachmentValueRepresentation(MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
