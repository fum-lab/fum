// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6f8cba474b1c97606a8dec7a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.rawAttachmentValueRepresentation(SCCaptureDynamicRange)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCCaptureDynamicRange) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCCaptureDynamicRange) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCStreamConfiguration.Preset.rawAttachmentValueRepresentation(SCStreamConfiguration.Preset)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCStreamConfiguration.Preset) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCStreamConfiguration.Preset) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
