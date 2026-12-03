// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVKit
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc22a1bc631a03945aee9f044_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVCaptureViewControlsStyle.rawAttachmentValueRepresentation(AVCaptureViewControlsStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureViewControlsStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureViewControlsStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVKit.AVPlayerViewControlsStyle.rawAttachmentValueRepresentation(AVPlayerViewControlsStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVPlayerViewControlsStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVPlayerViewControlsStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVKit.AVPlayerViewTrimResult.rawAttachmentValueRepresentation(AVPlayerViewTrimResult)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVPlayerViewTrimResult) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVPlayerViewTrimResult) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVKit.AVRoutePickerView.ButtonState.rawAttachmentValueRepresentation(AVRoutePickerView.ButtonState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVRoutePickerView.ButtonState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVRoutePickerView.ButtonState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
