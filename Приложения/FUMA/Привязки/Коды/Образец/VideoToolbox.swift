// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import VideoToolbox

@MainActor func примерVideoToolbox(_ значения: inout [String: String]) {
    значения["VideoToolbox.VTCompressionSessionOptionFlags.init(rawValue:UInt32)"] = String(VTCompressionSessionOptionFlags.beginFinalPass.rawValue as UInt32)
    значения["VideoToolbox.VTDecodeFrameFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in VTDecodeFrameFlags(rawValue: n).rawValue }
    значения["VideoToolbox.VTDecodeInfoFlags.init(rawValue:UInt32)"] = String(VTDecodeInfoFlags.asynchronous.rawValue as UInt32)
    значения["VideoToolbox.VTEncodeInfoFlags.init(rawValue:UInt32)"] = String(VTEncodeInfoFlags.asynchronous.rawValue as UInt32)
    значения["VideoToolbox.VTFrameProcessorError.Code.init(rawValue:Int)"] = String(VTFrameProcessorError.Code.assetDownloadFailed.rawValue as Int)
    значения["VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTFrameRateConversionConfiguration.QualityPrioritization.normal.rawValue as Int)
    значения["VideoToolbox.VTFrameRateConversionConfiguration.Revision.init(rawValue:Int)"] = String(VTFrameRateConversionConfiguration.Revision.revision1.rawValue as Int)
    значения["VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.init(rawValue:Int)"] = String(VTFrameRateConversionParameters.SubmissionMode.random.rawValue as Int)
    значения["VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.init(rawValue:Int)"] = String(VTHDRPerFrameMetadataGenerationSession.HDRFormat.dolbyVision.rawValue as Int)
    значения["VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTMotionBlurConfiguration.QualityPrioritization.normal.rawValue as Int)
    значения["VideoToolbox.VTMotionBlurConfiguration.Revision.init(rawValue:Int)"] = String(VTMotionBlurConfiguration.Revision.revision1.rawValue as Int)
    значения["VideoToolbox.VTMotionBlurParameters.SubmissionMode.init(rawValue:Int)"] = String(VTMotionBlurParameters.SubmissionMode.random.rawValue as Int)
    значения["VideoToolbox.VTMotionEstimationSession.BlockSize.init(rawValue:Int)"] = String(VTMotionEstimationSession.BlockSize.blockSize16x16.rawValue as Int)
    значения["VideoToolbox.VTMotionEstimationSession.FrameFlags.init(rawValue:UInt32)"] = String(VTMotionEstimationSession.FrameFlags.currentBufferWillBeNextReferenceBuffer.rawValue as UInt32)
    значения["VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTOpticalFlowConfiguration.QualityPrioritization.normal.rawValue as Int)
    значения["VideoToolbox.VTOpticalFlowConfiguration.Revision.init(rawValue:Int)"] = String(VTOpticalFlowConfiguration.Revision.revision1.rawValue as Int)
    значения["VideoToolbox.VTOpticalFlowParameters.SubmissionMode.init(rawValue:Int)"] = String(VTOpticalFlowParameters.SubmissionMode.random.rawValue as Int)
    значения["VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.InputType.image.rawValue as Int)
    значения["VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.ModelStatus.downloadRequired.rawValue as Int)
    значения["VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.QualityPrioritization.normal.rawValue as Int)
    значения["VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.init(rawValue:Int)"] = String(VTSuperResolutionScalerConfiguration.Revision.revision1.rawValue as Int)
    значения["VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.init(rawValue:Int)"] = String(VTSuperResolutionScalerParameters.SubmissionMode.random.rawValue as Int)
}
