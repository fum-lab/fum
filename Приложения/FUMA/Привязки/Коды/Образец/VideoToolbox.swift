// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import VideoToolbox

@MainActor func примерVideoToolbox(_ числа: inout [String: String]) {
    числа["VideoToolbox.VTCompressionSessionOptionFlags.init(rawValue:UInt32)"] = String(VTCompressionSessionOptionFlags.beginFinalPass.rawValue as UInt32)
    числа["VideoToolbox.VTDecodeFrameFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in VTDecodeFrameFlags(rawValue: n).rawValue }
    числа["VideoToolbox.VTDecodeInfoFlags.init(rawValue:UInt32)"] = String(VTDecodeInfoFlags.asynchronous.rawValue as UInt32)
    числа["VideoToolbox.VTEncodeInfoFlags.init(rawValue:UInt32)"] = String(VTEncodeInfoFlags.asynchronous.rawValue as UInt32)
    числа["VideoToolbox.VTFrameProcessorError.Code.init(rawValue:Int)"] = String(VTFrameProcessorError.Code.assetDownloadFailed.rawValue as Int)
    числа["VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTFrameRateConversionConfiguration.QualityPrioritization.normal.rawValue as Int)
    числа["VideoToolbox.VTFrameRateConversionConfiguration.Revision.init(rawValue:Int)"] = String(VTFrameRateConversionConfiguration.Revision.revision1.rawValue as Int)
    числа["VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.init(rawValue:Int)"] = String(VTFrameRateConversionParameters.SubmissionMode.random.rawValue as Int)
    числа["VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.init(rawValue:Int)"] = String(VTHDRPerFrameMetadataGenerationSession.HDRFormat.dolbyVision.rawValue as Int)
    числа["VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTMotionBlurConfiguration.QualityPrioritization.normal.rawValue as Int)
    числа["VideoToolbox.VTMotionBlurConfiguration.Revision.init(rawValue:Int)"] = String(VTMotionBlurConfiguration.Revision.revision1.rawValue as Int)
    числа["VideoToolbox.VTMotionBlurParameters.SubmissionMode.init(rawValue:Int)"] = String(VTMotionBlurParameters.SubmissionMode.random.rawValue as Int)
    числа["VideoToolbox.VTMotionEstimationSession.BlockSize.init(rawValue:Int)"] = String(VTMotionEstimationSession.BlockSize.blockSize16x16.rawValue as Int)
    числа["VideoToolbox.VTMotionEstimationSession.FrameFlags.init(rawValue:UInt32)"] = String(VTMotionEstimationSession.FrameFlags.currentBufferWillBeNextReferenceBuffer.rawValue as UInt32)
    числа["VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTOpticalFlowConfiguration.QualityPrioritization.normal.rawValue as Int)
    числа["VideoToolbox.VTOpticalFlowConfiguration.Revision.init(rawValue:Int)"] = String(VTOpticalFlowConfiguration.Revision.revision1.rawValue as Int)
    числа["VideoToolbox.VTOpticalFlowParameters.SubmissionMode.init(rawValue:Int)"] = String(VTOpticalFlowParameters.SubmissionMode.random.rawValue as Int)
    числа["VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.InputType.image.rawValue as Int)
    числа["VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.ModelStatus.downloadRequired.rawValue as Int)
    числа["VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.QualityPrioritization.normal.rawValue as Int)
    числа["VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.Revision.revision1.rawValue as Int)
    числа["VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.init(rawValue:Int)"] = String(VTSuperResolutionScalerParameters.SubmissionMode.random.rawValue as Int)
}
