// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б758956625d3036f03fbcb292_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureDevice.TransportControlsPlaybackMode.rawAttachmentValueRepresentation(AVCaptureDevice.TransportControlsPlaybackMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureDevice.TransportControlsPlaybackMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureDevice.TransportControlsPlaybackMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVContentAuthorizationStatus.rawAttachmentValueRepresentation(AVContentAuthorizationStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVContentAuthorizationStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVContentAuthorizationStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVVideoFieldMode.rawAttachmentValueRepresentation(AVVideoFieldMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVVideoFieldMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVVideoFieldMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
