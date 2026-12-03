// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SharedWithYou

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5e7729173289741ace949066_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWAttributionView.BackgroundStyle.rawAttachmentValueRepresentation(SWAttributionView.BackgroundStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWAttributionView.BackgroundStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWAttributionView.BackgroundStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SharedWithYou.SWAttributionView.DisplayContext.rawAttachmentValueRepresentation(SWAttributionView.DisplayContext)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWAttributionView.DisplayContext) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWAttributionView.DisplayContext) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SharedWithYou.SWAttributionView.HorizontalAlignment.rawAttachmentValueRepresentation(SWAttributionView.HorizontalAlignment)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWAttributionView.HorizontalAlignment) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWAttributionView.HorizontalAlignment) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SharedWithYou.SWHighlightCenterErrorCode.rawAttachmentValueRepresentation(SWHighlightCenterErrorCode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightCenterErrorCode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightCenterErrorCode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
