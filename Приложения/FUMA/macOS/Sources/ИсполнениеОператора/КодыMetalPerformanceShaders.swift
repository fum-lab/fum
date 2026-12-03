// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalPerformanceShaders

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMetalPerformanceShaders() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MetalPerformanceShaders.MPSAliasingStrategy.rawValue(MPSAliasingStrategy)", "UInt", "{ $0.rawValue } as @Sendable (MPSAliasingStrategy) -> UInt", { $0.rawValue } as @Sendable (MPSAliasingStrategy) -> UInt)
        добавить("MetalPerformanceShaders.MPSAlphaType.rawValue(MPSAlphaType)", "UInt", "{ $0.rawValue } as @Sendable (MPSAlphaType) -> UInt", { $0.rawValue } as @Sendable (MPSAlphaType) -> UInt)
        добавить("MetalPerformanceShaders.MPSCNNBatchNormalizationFlags.rawValue(MPSCNNBatchNormalizationFlags)", "UInt", "{ $0.rawValue } as @Sendable (MPSCNNBatchNormalizationFlags) -> UInt", { $0.rawValue } as @Sendable (MPSCNNBatchNormalizationFlags) -> UInt)
        добавить("MetalPerformanceShaders.MPSCNNBinaryConvolutionFlags.rawValue(MPSCNNBinaryConvolutionFlags)", "UInt", "{ $0.rawValue } as @Sendable (MPSCNNBinaryConvolutionFlags) -> UInt", { $0.rawValue } as @Sendable (MPSCNNBinaryConvolutionFlags) -> UInt)
        добавить("MetalPerformanceShaders.MPSCNNBinaryConvolutionType.rawValue(MPSCNNBinaryConvolutionType)", "UInt", "{ $0.rawValue } as @Sendable (MPSCNNBinaryConvolutionType) -> UInt", { $0.rawValue } as @Sendable (MPSCNNBinaryConvolutionType) -> UInt)
        добавить("MetalPerformanceShaders.MPSCNNConvolutionFlags.rawValue(MPSCNNConvolutionFlags)", "UInt", "{ $0.rawValue } as @Sendable (MPSCNNConvolutionFlags) -> UInt", { $0.rawValue } as @Sendable (MPSCNNConvolutionFlags) -> UInt)
        добавить("MetalPerformanceShaders.MPSCNNConvolutionGradientOption.rawValue(MPSCNNConvolutionGradientOption)", "UInt", "{ $0.rawValue } as @Sendable (MPSCNNConvolutionGradientOption) -> UInt", { $0.rawValue } as @Sendable (MPSCNNConvolutionGradientOption) -> UInt)
        добавить("MetalPerformanceShaders.MPSCNNConvolutionWeightsLayout.rawValue(MPSCNNConvolutionWeightsLayout)", "UInt32", "{ $0.rawValue } as @Sendable (MPSCNNConvolutionWeightsLayout) -> UInt32", { $0.rawValue } as @Sendable (MPSCNNConvolutionWeightsLayout) -> UInt32)
        добавить("MetalPerformanceShaders.MPSCNNLossType.rawValue(MPSCNNLossType)", "UInt32", "{ $0.rawValue } as @Sendable (MPSCNNLossType) -> UInt32", { $0.rawValue } as @Sendable (MPSCNNLossType) -> UInt32)
        добавить("MetalPerformanceShaders.MPSCNNNeuronType.rawValue(MPSCNNNeuronType)", "Int32", "{ $0.rawValue } as @Sendable (MPSCNNNeuronType) -> Int32", { $0.rawValue } as @Sendable (MPSCNNNeuronType) -> Int32)
        добавить("MetalPerformanceShaders.MPSCNNReductionType.rawValue(MPSCNNReductionType)", "Int32", "{ $0.rawValue } as @Sendable (MPSCNNReductionType) -> Int32", { $0.rawValue } as @Sendable (MPSCNNReductionType) -> Int32)
        добавить("MetalPerformanceShaders.MPSCNNWeightsQuantizationType.rawValue(MPSCNNWeightsQuantizationType)", "UInt32", "{ $0.rawValue } as @Sendable (MPSCNNWeightsQuantizationType) -> UInt32", { $0.rawValue } as @Sendable (MPSCNNWeightsQuantizationType) -> UInt32)
        добавить("MetalPerformanceShaders.MPSDataLayout.rawValue(MPSDataLayout)", "UInt", "{ $0.rawValue } as @Sendable (MPSDataLayout) -> UInt", { $0.rawValue } as @Sendable (MPSDataLayout) -> UInt)
        добавить("MetalPerformanceShaders.MPSDataType.rawValue(MPSDataType)", "UInt32", "{ $0.rawValue } as @Sendable (MPSDataType) -> UInt32", { $0.rawValue } as @Sendable (MPSDataType) -> UInt32)
        добавить("MetalPerformanceShaders.MPSDeviceOptions.rawValue(MPSDeviceOptions)", "UInt", "{ $0.rawValue } as @Sendable (MPSDeviceOptions) -> UInt", { $0.rawValue } as @Sendable (MPSDeviceOptions) -> UInt)
        добавить("MetalPerformanceShaders.MPSFColorConversionOptions.rawValue(MPSFColorConversionOptions)", "UInt64", "{ $0.rawValue } as @Sendable (MPSFColorConversionOptions) -> UInt64", { $0.rawValue } as @Sendable (MPSFColorConversionOptions) -> UInt64)
        добавить("MetalPerformanceShaders.MPSFloatDataTypeBit.rawValue(MPSFloatDataTypeBit)", "UInt32", "{ $0.rawValue } as @Sendable (MPSFloatDataTypeBit) -> UInt32", { $0.rawValue } as @Sendable (MPSFloatDataTypeBit) -> UInt32)
        добавить("MetalPerformanceShaders.MPSFloatDataTypeShift.rawValue(MPSFloatDataTypeShift)", "UInt32", "{ $0.rawValue } as @Sendable (MPSFloatDataTypeShift) -> UInt32", { $0.rawValue } as @Sendable (MPSFloatDataTypeShift) -> UInt32)
        добавить("MetalPerformanceShaders.MPSImageEdgeMode.rawValue(MPSImageEdgeMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSImageEdgeMode) -> UInt", { $0.rawValue } as @Sendable (MPSImageEdgeMode) -> UInt)
        добавить("MetalPerformanceShaders.MPSImageFeatureChannelFormat.rawValue(MPSImageFeatureChannelFormat)", "UInt", "{ $0.rawValue } as @Sendable (MPSImageFeatureChannelFormat) -> UInt", { $0.rawValue } as @Sendable (MPSImageFeatureChannelFormat) -> UInt)
        добавить("MetalPerformanceShaders.MPSIntersectionDataType.rawValue(MPSIntersectionDataType)", "UInt", "{ $0.rawValue } as @Sendable (MPSIntersectionDataType) -> UInt", { $0.rawValue } as @Sendable (MPSIntersectionDataType) -> UInt)
        добавить("MetalPerformanceShaders.MPSIntersectionType.rawValue(MPSIntersectionType)", "UInt", "{ $0.rawValue } as @Sendable (MPSIntersectionType) -> UInt", { $0.rawValue } as @Sendable (MPSIntersectionType) -> UInt)
        добавить("MetalPerformanceShaders.MPSKernelOptions.rawValue(MPSKernelOptions)", "UInt", "{ $0.rawValue } as @Sendable (MPSKernelOptions) -> UInt", { $0.rawValue } as @Sendable (MPSKernelOptions) -> UInt)
        добавить("MetalPerformanceShaders.MPSMatrixDecompositionStatus.rawValue(MPSMatrixDecompositionStatus)", "Int32", "{ $0.rawValue } as @Sendable (MPSMatrixDecompositionStatus) -> Int32", { $0.rawValue } as @Sendable (MPSMatrixDecompositionStatus) -> Int32)
        добавить("MetalPerformanceShaders.MPSMatrixRandomDistribution.rawValue(MPSMatrixRandomDistribution)", "UInt", "{ $0.rawValue } as @Sendable (MPSMatrixRandomDistribution) -> UInt", { $0.rawValue } as @Sendable (MPSMatrixRandomDistribution) -> UInt)
        добавить("MetalPerformanceShaders.MPSNDArrayQuantizationScheme.rawValue(MPSNDArrayQuantizationScheme)", "UInt", "{ $0.rawValue } as @Sendable (MPSNDArrayQuantizationScheme) -> UInt", { $0.rawValue } as @Sendable (MPSNDArrayQuantizationScheme) -> UInt)
        добавить("MetalPerformanceShaders.MPSNNComparisonType.rawValue(MPSNNComparisonType)", "UInt", "{ $0.rawValue } as @Sendable (MPSNNComparisonType) -> UInt", { $0.rawValue } as @Sendable (MPSNNComparisonType) -> UInt)
        добавить("MetalPerformanceShaders.MPSNNConvolutionAccumulatorPrecisionOption.rawValue(MPSNNConvolutionAccumulatorPrecisionOption)", "UInt", "{ $0.rawValue } as @Sendable (MPSNNConvolutionAccumulatorPrecisionOption) -> UInt", { $0.rawValue } as @Sendable (MPSNNConvolutionAccumulatorPrecisionOption) -> UInt)
        добавить("MetalPerformanceShaders.MPSNNPaddingMethod.rawValue(MPSNNPaddingMethod)", "UInt", "{ $0.rawValue } as @Sendable (MPSNNPaddingMethod) -> UInt", { $0.rawValue } as @Sendable (MPSNNPaddingMethod) -> UInt)
        добавить("MetalPerformanceShaders.MPSNNRegularizationType.rawValue(MPSNNRegularizationType)", "UInt", "{ $0.rawValue } as @Sendable (MPSNNRegularizationType) -> UInt", { $0.rawValue } as @Sendable (MPSNNRegularizationType) -> UInt)
        добавить("MetalPerformanceShaders.MPSNNTrainingStyle.rawValue(MPSNNTrainingStyle)", "UInt", "{ $0.rawValue } as @Sendable (MPSNNTrainingStyle) -> UInt", { $0.rawValue } as @Sendable (MPSNNTrainingStyle) -> UInt)
        добавить("MetalPerformanceShaders.MPSPurgeableState.rawValue(MPSPurgeableState)", "UInt", "{ $0.rawValue } as @Sendable (MPSPurgeableState) -> UInt", { $0.rawValue } as @Sendable (MPSPurgeableState) -> UInt)
        добавить("MetalPerformanceShaders.MPSRNNBidirectionalCombineMode.rawValue(MPSRNNBidirectionalCombineMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSRNNBidirectionalCombineMode) -> UInt", { $0.rawValue } as @Sendable (MPSRNNBidirectionalCombineMode) -> UInt)
        добавить("MetalPerformanceShaders.MPSRNNMatrixId.rawValue(MPSRNNMatrixId)", "UInt", "{ $0.rawValue } as @Sendable (MPSRNNMatrixId) -> UInt", { $0.rawValue } as @Sendable (MPSRNNMatrixId) -> UInt)
        добавить("MetalPerformanceShaders.MPSRNNSequenceDirection.rawValue(MPSRNNSequenceDirection)", "UInt", "{ $0.rawValue } as @Sendable (MPSRNNSequenceDirection) -> UInt", { $0.rawValue } as @Sendable (MPSRNNSequenceDirection) -> UInt)
        добавить("MetalPerformanceShaders.MPSRayDataType.rawValue(MPSRayDataType)", "UInt", "{ $0.rawValue } as @Sendable (MPSRayDataType) -> UInt", { $0.rawValue } as @Sendable (MPSRayDataType) -> UInt)
        добавить("MetalPerformanceShaders.MPSStateResourceType.rawValue(MPSStateResourceType)", "UInt", "{ $0.rawValue } as @Sendable (MPSStateResourceType) -> UInt", { $0.rawValue } as @Sendable (MPSStateResourceType) -> UInt)
        добавить("MetalPerformanceShaders.MPSTemporalWeighting.rawValue(MPSTemporalWeighting)", "UInt", "{ $0.rawValue } as @Sendable (MPSTemporalWeighting) -> UInt", { $0.rawValue } as @Sendable (MPSTemporalWeighting) -> UInt)
        добавить("MetalPerformanceShaders.MPSTransformType.rawValue(MPSTransformType)", "UInt", "{ $0.rawValue } as @Sendable (MPSTransformType) -> UInt", { $0.rawValue } as @Sendable (MPSTransformType) -> UInt)
    }
}
#endif
