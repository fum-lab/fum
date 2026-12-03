// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MetalPerformanceShaders

@MainActor func примерMetalPerformanceShaders(_ значения: inout [String: String]) {
    значения["MetalPerformanceShaders.MPSAliasingStrategy.init(rawValue:UInt)"] = String(MPSAliasingStrategy.aliasingReserved.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSAlphaType.init(rawValue:UInt)"] = String(MPSAlphaType.alphaIsOne.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSCNNBatchNormalizationFlags.init(rawValue:UInt)"] = String(MPSCNNBatchNormalizationFlags.CalculateStatisticsAutomatic.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSCNNBinaryConvolutionFlags.init(rawValue:UInt)"] = String(MPSCNNBinaryConvolutionFlags.none.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSCNNBinaryConvolutionType.init(rawValue:UInt)"] = String(MPSCNNBinaryConvolutionType.AND.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSCNNConvolutionFlags.init(rawValue:UInt)"] = String(MPSCNNConvolutionFlags.none.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSCNNConvolutionGradientOption.init(rawValue:UInt)"] = String(MPSCNNConvolutionGradientOption.all.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSCNNConvolutionWeightsLayout.init(rawValue:UInt32)"] = String(MPSCNNConvolutionWeightsLayout.OHWI.rawValue as UInt32)
    значения["MetalPerformanceShaders.MPSCNNLossType.init(rawValue:UInt32)"] = String(MPSCNNLossType.categoricalCrossEntropy.rawValue as UInt32)
    значения["MetalPerformanceShaders.MPSCNNNeuronType.init(rawValue:Int32)"] = String(MPSCNNNeuronType.ELU.rawValue as Int32)
    значения["MetalPerformanceShaders.MPSCNNReductionType.init(rawValue:Int32)"] = String(MPSCNNReductionType.count.rawValue as Int32)
    значения["MetalPerformanceShaders.MPSCNNWeightsQuantizationType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSCNNWeightsQuantizationType(rawValue: n)?.rawValue }
    значения["MetalPerformanceShaders.MPSCustomKernelIndex.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSCustomKernelIndex(rawValue: n).rawValue }
    значения["MetalPerformanceShaders.MPSDataLayout.init(rawValue:UInt)"] = String(MPSDataLayout.HeightxWidthxFeatureChannels.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSDataType.init(rawValue:UInt32)"] = String(MPSDataType.alternateEncodingBit.rawValue as UInt32)
    значения["MetalPerformanceShaders.MPSDeviceCapsValues.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSDeviceCapsValues(rawValue: n).rawValue }
    значения["MetalPerformanceShaders.MPSDeviceOptions.init(rawValue:UInt)"] = String(MPSDeviceOptions.Default.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSFColorConversionOptions.init(rawValue:UInt64)"] = String(MPSFColorConversionOptions.colorConversionOptionsPrecisionMask.rawValue as UInt64)
    значения["MetalPerformanceShaders.MPSFloatDataTypeBit.init(rawValue:UInt32)"] = String(MPSFloatDataTypeBit.exponentBit.rawValue as UInt32)
    значения["MetalPerformanceShaders.MPSFloatDataTypeShift.init(rawValue:UInt32)"] = String(MPSFloatDataTypeShift.exponentShift.rawValue as UInt32)
    значения["MetalPerformanceShaders.MPSImageEdgeMode.init(rawValue:UInt)"] = String(MPSImageEdgeMode.clamp.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSImageFeatureChannelFormat.init(rawValue:UInt)"] = String(MPSImageFeatureChannelFormat.count.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSImageType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSImageType(rawValue: n).rawValue }
    значения["MetalPerformanceShaders.MPSIntersectionDataType.init(rawValue:UInt)"] = String(MPSIntersectionDataType.distance.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSIntersectionType.init(rawValue:UInt)"] = String(MPSIntersectionType.any.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSKernelOptions.init(rawValue:UInt)"] = String(MPSKernelOptions.allowReducedPrecision.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSMatrixDecompositionStatus.init(rawValue:Int32)"] = String(MPSMatrixDecompositionStatus.failure.rawValue as Int32)
    значения["MetalPerformanceShaders.MPSMatrixRandomDistribution.init(rawValue:UInt)"] = String(MPSMatrixRandomDistribution.default.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSNDArrayQuantizationScheme.init(rawValue:UInt)"] = String(MPSNDArrayQuantizationScheme.none.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSNNComparisonType.init(rawValue:UInt)"] = String(MPSNNComparisonType.equal.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSNNConvolutionAccumulatorPrecisionOption.init(rawValue:UInt)"] = String(MPSNNConvolutionAccumulatorPrecisionOption.float.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSNNPaddingMethod.init(rawValue:UInt)"] = String(MPSNNPaddingMethod.addRemainderToBottomLeft.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSNNRegularizationType.init(rawValue:UInt)"] = String(MPSNNRegularizationType.L1.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSNNTrainingStyle.init(rawValue:UInt)"] = String(MPSNNTrainingStyle.UpdateDeviceNone.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSPurgeableState.init(rawValue:UInt)"] = String(MPSPurgeableState.allocationDeferred.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSRNNBidirectionalCombineMode.init(rawValue:UInt)"] = String(MPSRNNBidirectionalCombineMode.add.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSRNNMatrixId.init(rawValue:UInt)"] = String(MPSRNNMatrixId.SingleGateInputWeights.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSRNNSequenceDirection.init(rawValue:UInt)"] = String(MPSRNNSequenceDirection.backward.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSRayDataType.init(rawValue:UInt)"] = String(MPSRayDataType.originDirection.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSStateResourceType.init(rawValue:UInt)"] = String(MPSStateResourceType.buffer.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSTemporalWeighting.init(rawValue:UInt)"] = String(MPSTemporalWeighting.average.rawValue as UInt)
    значения["MetalPerformanceShaders.MPSTransformType.init(rawValue:UInt)"] = String(MPSTransformType.float4x4.rawValue as UInt)
}
