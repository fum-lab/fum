// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import VideoToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf285104e13dd3b091aedc362_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VideoToolbox.VTCompressionSessionGetPixelBufferPool(VTCompressionSession)", "CoreVideo.CVPixelBufferPool?", "VideoToolbox.VTCompressionSessionGetPixelBufferPool as @MainActor @Sendable (VTCompressionSession) -> CoreVideo.CVPixelBufferPool?", VideoToolbox.VTCompressionSessionGetPixelBufferPool as @MainActor @Sendable (VTCompressionSession) -> CoreVideo.CVPixelBufferPool?, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTCompressionSessionOptionFlags.rawAttachmentValueRepresentation(VTCompressionSessionOptionFlags)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTCompressionSessionOptionFlags) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTCompressionSessionOptionFlags) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTDecodeFrameFlags.rawAttachmentValueRepresentation(VTDecodeFrameFlags)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTDecodeFrameFlags) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTDecodeFrameFlags) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTDecodeInfoFlags.rawAttachmentValueRepresentation(VTDecodeInfoFlags)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTDecodeInfoFlags) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTDecodeInfoFlags) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTEncodeInfoFlags.rawAttachmentValueRepresentation(VTEncodeInfoFlags)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTEncodeInfoFlags) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTEncodeInfoFlags) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTFrameProcessorError.Code.rawAttachmentValueRepresentation(VTFrameProcessorError.Code)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTFrameProcessorError.Code) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTFrameProcessorError.Code) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTFrameProcessorFrame.ReadOnlyFrame.frame(VTFrameProcessorFrame.ReadOnlyFrame)", "CoreVideo.CVReadOnlyPixelBuffer", "{ $0.frame } as @Sendable (VTFrameProcessorFrame.ReadOnlyFrame) -> CoreVideo.CVReadOnlyPixelBuffer", { $0.frame } as @Sendable (VTFrameProcessorFrame.ReadOnlyFrame) -> CoreVideo.CVReadOnlyPixelBuffer, зависимости: ["CoreVideo"])
        добавить("VideoToolbox.VTMotionEstimationSession.BlockSize.rawAttachmentValueRepresentation(VTMotionEstimationSession.BlockSize)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTMotionEstimationSession.BlockSize) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTMotionEstimationSession.BlockSize) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTMotionEstimationSession.FrameFlags.rawAttachmentValueRepresentation(VTMotionEstimationSession.FrameFlags)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTMotionEstimationSession.FrameFlags) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTMotionEstimationSession.FrameFlags) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VideoToolbox.VTMotionEstimationSession.Motion.motionVector(VTMotionEstimationSession.Motion)", "CoreVideo.CVReadOnlyPixelBuffer", "{ $0.motionVector } as @Sendable (VTMotionEstimationSession.Motion) -> CoreVideo.CVReadOnlyPixelBuffer", { $0.motionVector } as @Sendable (VTMotionEstimationSession.Motion) -> CoreVideo.CVReadOnlyPixelBuffer, зависимости: ["CoreVideo"])
        добавитьОжидание("VideoToolbox.VTMotionEstimationSession.motion(VTMotionEstimationSession,CoreVideo.CVReadOnlyPixelBuffer,CoreVideo.CVReadOnlyPixelBuffer,VTMotionEstimationSession.FrameFlags) async throws", "VTMotionEstimationSession.Motion", "{ try await $0.motion(of: $1, comparedTo: $2, flags: $3) } as @Sendable (VTMotionEstimationSession, CoreVideo.CVReadOnlyPixelBuffer, CoreVideo.CVReadOnlyPixelBuffer, VTMotionEstimationSession.FrameFlags) async throws -> VTMotionEstimationSession.Motion", { try await $0.motion(of: $1, comparedTo: $2, flags: $3) } as @Sendable (VTMotionEstimationSession, CoreVideo.CVReadOnlyPixelBuffer, CoreVideo.CVReadOnlyPixelBuffer, VTMotionEstimationSession.FrameFlags) async throws -> VTMotionEstimationSession.Motion, зависимости: ["CoreVideo"])
    }
}
#endif
