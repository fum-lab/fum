// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import VideoToolbox

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыVideoToolbox() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("VideoToolbox.VTCompressionSessionOptionFlags.rawValue(VTCompressionSessionOptionFlags)", "UInt32", "{ $0.rawValue } as @Sendable (VTCompressionSessionOptionFlags) -> UInt32", { $0.rawValue } as @Sendable (VTCompressionSessionOptionFlags) -> UInt32)
        добавить("VideoToolbox.VTDecodeFrameFlags.rawValue(VTDecodeFrameFlags)", "UInt32", "{ $0.rawValue } as @Sendable (VTDecodeFrameFlags) -> UInt32", { $0.rawValue } as @Sendable (VTDecodeFrameFlags) -> UInt32)
        добавить("VideoToolbox.VTDecodeInfoFlags.rawValue(VTDecodeInfoFlags)", "UInt32", "{ $0.rawValue } as @Sendable (VTDecodeInfoFlags) -> UInt32", { $0.rawValue } as @Sendable (VTDecodeInfoFlags) -> UInt32)
        добавить("VideoToolbox.VTEncodeInfoFlags.rawValue(VTEncodeInfoFlags)", "UInt32", "{ $0.rawValue } as @Sendable (VTEncodeInfoFlags) -> UInt32", { $0.rawValue } as @Sendable (VTEncodeInfoFlags) -> UInt32)
        добавить("VideoToolbox.VTFrameProcessorError.Code.rawValue(VTFrameProcessorError.Code)", "Int", "{ $0.rawValue } as @Sendable (VTFrameProcessorError.Code) -> Int", { $0.rawValue } as @Sendable (VTFrameProcessorError.Code) -> Int)
        добавить("VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.rawValue(VTFrameRateConversionConfiguration.QualityPrioritization)", "Int", "{ $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.QualityPrioritization) -> Int", { $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.QualityPrioritization) -> Int)
        добавить("VideoToolbox.VTFrameRateConversionConfiguration.Revision.rawValue(VTFrameRateConversionConfiguration.Revision)", "Int", "{ $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.Revision) -> Int", { $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.Revision) -> Int)
        добавить("VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.rawValue(VTFrameRateConversionParameters.SubmissionMode)", "Int", "{ $0.rawValue } as @Sendable (VTFrameRateConversionParameters.SubmissionMode) -> Int", { $0.rawValue } as @Sendable (VTFrameRateConversionParameters.SubmissionMode) -> Int)
        добавить("VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.rawValue(VTMotionBlurConfiguration.QualityPrioritization)", "Int", "{ $0.rawValue } as @Sendable (VTMotionBlurConfiguration.QualityPrioritization) -> Int", { $0.rawValue } as @Sendable (VTMotionBlurConfiguration.QualityPrioritization) -> Int)
        добавить("VideoToolbox.VTMotionBlurConfiguration.Revision.rawValue(VTMotionBlurConfiguration.Revision)", "Int", "{ $0.rawValue } as @Sendable (VTMotionBlurConfiguration.Revision) -> Int", { $0.rawValue } as @Sendable (VTMotionBlurConfiguration.Revision) -> Int)
        добавить("VideoToolbox.VTMotionBlurParameters.SubmissionMode.rawValue(VTMotionBlurParameters.SubmissionMode)", "Int", "{ $0.rawValue } as @Sendable (VTMotionBlurParameters.SubmissionMode) -> Int", { $0.rawValue } as @Sendable (VTMotionBlurParameters.SubmissionMode) -> Int)
        добавить("VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.rawValue(VTOpticalFlowConfiguration.QualityPrioritization)", "Int", "{ $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.QualityPrioritization) -> Int", { $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.QualityPrioritization) -> Int)
        добавить("VideoToolbox.VTOpticalFlowConfiguration.Revision.rawValue(VTOpticalFlowConfiguration.Revision)", "Int", "{ $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.Revision) -> Int", { $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.Revision) -> Int)
        добавить("VideoToolbox.VTOpticalFlowParameters.SubmissionMode.rawValue(VTOpticalFlowParameters.SubmissionMode)", "Int", "{ $0.rawValue } as @Sendable (VTOpticalFlowParameters.SubmissionMode) -> Int", { $0.rawValue } as @Sendable (VTOpticalFlowParameters.SubmissionMode) -> Int)
        добавить("VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.rawValue(VTSuperResolutionScalerConfiguration.InputType)", "Int", "{ $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.InputType) -> Int", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.InputType) -> Int)
        добавить("VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.rawValue(VTSuperResolutionScalerConfiguration.ModelStatus)", "Int", "{ $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.ModelStatus) -> Int", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.ModelStatus) -> Int)
        добавить("VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.rawValue(VTSuperResolutionScalerConfiguration.QualityPrioritization)", "Int", "{ $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.QualityPrioritization) -> Int", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.QualityPrioritization) -> Int)
        добавить("VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.rawValue(VTSuperResolutionScalerConfiguration.Revision)", "Int", "{ $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.Revision) -> Int", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.Revision) -> Int)
        добавить("VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.rawValue(VTSuperResolutionScalerParameters.SubmissionMode)", "Int", "{ $0.rawValue } as @Sendable (VTSuperResolutionScalerParameters.SubmissionMode) -> Int", { $0.rawValue } as @Sendable (VTSuperResolutionScalerParameters.SubmissionMode) -> Int)
    }
}
#endif
