// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MetalPerformanceShaders

@MainActor func примерMetalPerformanceShaders(_ числа: inout [String: String]) {
    числа["MetalPerformanceShaders.MPSAliasingStrategy.init(rawValue:UInt)"] = String(MPSAliasingStrategy.aliasingReserved.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSAlphaType.init(rawValue:UInt)"] = String(MPSAlphaType.alphaIsOne.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSCNNBatchNormalizationFlags.init(rawValue:UInt)"] = String(MPSCNNBatchNormalizationFlags.CalculateStatisticsAutomatic.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSCNNBinaryConvolutionFlags.init(rawValue:UInt)"] = String(MPSCNNBinaryConvolutionFlags.none.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSCNNBinaryConvolutionType.init(rawValue:UInt)"] = String(MPSCNNBinaryConvolutionType.AND.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSCNNConvolutionFlags.init(rawValue:UInt)"] = String(MPSCNNConvolutionFlags.none.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSCNNConvolutionGradientOption.init(rawValue:UInt)"] = String(MPSCNNConvolutionGradientOption.all.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSCNNConvolutionWeightsLayout.init(rawValue:UInt32)"] = String(MPSCNNConvolutionWeightsLayout.OHWI.rawValue as UInt32)
    числа["MetalPerformanceShaders.MPSCNNLossType.init(rawValue:UInt32)"] = String(MPSCNNLossType.categoricalCrossEntropy.rawValue as UInt32)
    числа["MetalPerformanceShaders.MPSCNNNeuronType.init(rawValue:Int32)"] = String(MPSCNNNeuronType.ELU.rawValue as Int32)
    числа["MetalPerformanceShaders.MPSCNNReductionType.init(rawValue:Int32)"] = String(MPSCNNReductionType.count.rawValue as Int32)
    числа["MetalPerformanceShaders.MPSCNNWeightsQuantizationType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSCNNWeightsQuantizationType(rawValue: n)?.rawValue }
    числа["MetalPerformanceShaders.MPSCustomKernelIndex.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSCustomKernelIndex(rawValue: n).rawValue }
    числа["MetalPerformanceShaders.MPSDataLayout.init(rawValue:UInt)"] = String(MPSDataLayout.HeightxWidthxFeatureChannels.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSDataType.init(rawValue:UInt32)"] = String(MPSDataType.alternateEncodingBit.rawValue as UInt32)
    числа["MetalPerformanceShaders.MPSDeviceCapsValues.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSDeviceCapsValues(rawValue: n).rawValue }
    числа["MetalPerformanceShaders.MPSDeviceOptions.init(rawValue:UInt)"] = String(MPSDeviceOptions.Default.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSFColorConversionOptions.init(rawValue:UInt64)"] = String(MPSFColorConversionOptions.colorConversionOptionsPrecisionMask.rawValue as UInt64)
    числа["MetalPerformanceShaders.MPSFloatDataTypeBit.init(rawValue:UInt32)"] = String(MPSFloatDataTypeBit.exponentBit.rawValue as UInt32)
    числа["MetalPerformanceShaders.MPSFloatDataTypeShift.init(rawValue:UInt32)"] = String(MPSFloatDataTypeShift.exponentShift.rawValue as UInt32)
    числа["MetalPerformanceShaders.MPSImageEdgeMode.init(rawValue:UInt)"] = String(MPSImageEdgeMode.clamp.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSImageFeatureChannelFormat.init(rawValue:UInt)"] = String(MPSImageFeatureChannelFormat.count.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSImageType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MPSImageType(rawValue: n).rawValue }
    числа["MetalPerformanceShaders.MPSIntersectionDataType.init(rawValue:UInt)"] = String(MPSIntersectionDataType.distance.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSIntersectionType.init(rawValue:UInt)"] = String(MPSIntersectionType.any.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSKernelOptions.init(rawValue:UInt)"] = String(MPSKernelOptions.allowReducedPrecision.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSMatrixDecompositionStatus.init(rawValue:Int32)"] = String(MPSMatrixDecompositionStatus.failure.rawValue as Int32)
    числа["MetalPerformanceShaders.MPSMatrixRandomDistribution.init(rawValue:UInt)"] = String(MPSMatrixRandomDistribution.default.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSNDArrayQuantizationScheme.init(rawValue:UInt)"] = String(MPSNDArrayQuantizationScheme.none.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSNNComparisonType.init(rawValue:UInt)"] = String(MPSNNComparisonType.equal.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSNNConvolutionAccumulatorPrecisionOption.init(rawValue:UInt)"] = String(MPSNNConvolutionAccumulatorPrecisionOption.float.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSNNPaddingMethod.init(rawValue:UInt)"] = String(MPSNNPaddingMethod.addRemainderToBottomLeft.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSNNRegularizationType.init(rawValue:UInt)"] = String(MPSNNRegularizationType.L1.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSNNTrainingStyle.init(rawValue:UInt)"] = String(MPSNNTrainingStyle.UpdateDeviceNone.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSPurgeableState.init(rawValue:UInt)"] = String(MPSPurgeableState.allocationDeferred.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSRNNBidirectionalCombineMode.init(rawValue:UInt)"] = String(MPSRNNBidirectionalCombineMode.add.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSRNNMatrixId.init(rawValue:UInt)"] = String(MPSRNNMatrixId.SingleGateInputWeights.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSRNNSequenceDirection.init(rawValue:UInt)"] = String(MPSRNNSequenceDirection.backward.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSRayDataType.init(rawValue:UInt)"] = String(MPSRayDataType.originDirection.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSStateResourceType.init(rawValue:UInt)"] = String(MPSStateResourceType.buffer.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSTemporalWeighting.init(rawValue:UInt)"] = String(MPSTemporalWeighting.average.rawValue as UInt)
    числа["MetalPerformanceShaders.MPSTransformType.init(rawValue:UInt)"] = String(MPSTransformType.float4x4.rawValue as UInt)
}
