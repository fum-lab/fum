// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func б4005e13ce9626b62bc6500ce() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureDevice.AspectRatio.rawAttachmentValueRepresentation(AVCaptureDevice.AspectRatio)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureDevice.AspectRatio) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureDevice.AspectRatio) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVCaptureVideoOrientation.rawAttachmentValueRepresentation(AVCaptureVideoOrientation)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureVideoOrientation) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVCaptureVideoOrientation) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
