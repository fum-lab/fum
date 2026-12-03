// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1b043a670cfbee52c7f622e4_0() {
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
#endif
