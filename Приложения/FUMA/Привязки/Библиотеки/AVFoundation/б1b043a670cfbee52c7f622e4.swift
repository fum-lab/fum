// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import Foundation

extension КаталогAPI {
    mutating func б1b043a670cfbee52c7f622e4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureInput.Port.clock(AVCaptureInput.Port)", "CoreMedia.CMClock?", "{ $0.clock } as @MainActor @Sendable (AVCaptureInput.Port) -> CoreMedia.CMClock?", { $0.clock } as @MainActor @Sendable (AVCaptureInput.Port) -> CoreMedia.CMClock?, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVCaptureInput.Port.formatDescription(AVCaptureInput.Port)", "CoreMedia.CMFormatDescription?", "{ $0.formatDescription } as @MainActor @Sendable (AVCaptureInput.Port) -> CoreMedia.CMFormatDescription?", { $0.formatDescription } as @MainActor @Sendable (AVCaptureInput.Port) -> CoreMedia.CMFormatDescription?, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVCaptureVideoDataOutput.recommendedMediaTimeScaleForAssetWriter(AVCaptureVideoDataOutput)", "CoreMedia.CMTimeScale", "{ $0.recommendedMediaTimeScaleForAssetWriter } as @MainActor @Sendable (AVCaptureVideoDataOutput) -> CoreMedia.CMTimeScale", { $0.recommendedMediaTimeScaleForAssetWriter } as @MainActor @Sendable (AVCaptureVideoDataOutput) -> CoreMedia.CMTimeScale, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVExternalSyncDevice.clock(AVExternalSyncDevice)", "CoreMedia.CMClock?", "{ $0.clock } as @MainActor @Sendable (AVExternalSyncDevice) -> CoreMedia.CMClock?", { $0.clock } as @MainActor @Sendable (AVExternalSyncDevice) -> CoreMedia.CMClock?, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("AVFoundation.AVMetadataCinematicVideoMetadataObject.cinematicVideoMetadataFormatDescription()", "CoreMedia.CMFormatDescription?", "{ AVMetadataCinematicVideoMetadataObject.cinematicVideoMetadataFormatDescription } as @Sendable () -> CoreMedia.CMFormatDescription?", { AVMetadataCinematicVideoMetadataObject.cinematicVideoMetadataFormatDescription } as @Sendable () -> CoreMedia.CMFormatDescription?, зависимости: ["CoreMedia"])
    }
}
