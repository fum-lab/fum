// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0fd59ad8bbe6dbf761193fc2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAssetDownloadedAssetEvictionPriority.rawAttachmentValueRepresentation(AVAssetDownloadedAssetEvictionPriority)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVAssetDownloadedAssetEvictionPriority) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVAssetDownloadedAssetEvictionPriority) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVAssetWriter.inputTaggedPixelBufferGroupReceiver(AVAssetWriter,AVAssetWriterInput,CoreVideo.CVPixelBufferCreationAttributes?)", "AVAssetWriterInput.TaggedPixelBufferGroupReceiver", "{ $0.inputTaggedPixelBufferGroupReceiver(for: $1, pixelBufferAttributes: $2) } as @MainActor @Sendable (AVAssetWriter, AVAssetWriterInput, CoreVideo.CVPixelBufferCreationAttributes?) -> AVAssetWriterInput.TaggedPixelBufferGroupReceiver", { $0.inputTaggedPixelBufferGroupReceiver(for: $1, pixelBufferAttributes: $2) } as @MainActor @Sendable (AVAssetWriter, AVAssetWriterInput, CoreVideo.CVPixelBufferCreationAttributes?) -> AVAssetWriterInput.TaggedPixelBufferGroupReceiver, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVAssetWriterInput.TaggedPixelBufferGroupReceiver.sourcePixelBufferAttributes(AVAssetWriterInput.TaggedPixelBufferGroupReceiver)", "CoreVideo.CVPixelBufferCreationAttributes?", "{ $0.sourcePixelBufferAttributes } as @MainActor @Sendable (AVAssetWriterInput.TaggedPixelBufferGroupReceiver) -> CoreVideo.CVPixelBufferCreationAttributes?", { $0.sourcePixelBufferAttributes } as @MainActor @Sendable (AVAssetWriterInput.TaggedPixelBufferGroupReceiver) -> CoreVideo.CVPixelBufferCreationAttributes?, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVMovieWritingOptions.rawAttachmentValueRepresentation(AVMovieWritingOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVMovieWritingOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVMovieWritingOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVFoundation.AVVideoComposition.PerFrameHDRDisplayMetadataPolicy.rawAttachmentValueRepresentation(AVVideoComposition.PerFrameHDRDisplayMetadataPolicy)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVVideoComposition.PerFrameHDRDisplayMetadataPolicy) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVVideoComposition.PerFrameHDRDisplayMetadataPolicy) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
