// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalPerformanceShadersGraph

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMetalPerformanceShadersGraph() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MetalPerformanceShadersGraph.MPSGraphDeploymentPlatform.rawValue(MPSGraphDeploymentPlatform)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphDeploymentPlatform) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphDeploymentPlatform) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphDeviceType.rawValue(MPSGraphDeviceType)", "UInt32", "{ $0.rawValue } as @Sendable (MPSGraphDeviceType) -> UInt32", { $0.rawValue } as @Sendable (MPSGraphDeviceType) -> UInt32)
        добавить("MetalPerformanceShadersGraph.MPSGraphExecutionStage.rawValue(MPSGraphExecutionStage)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphExecutionStage) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphExecutionStage) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphFFTScalingMode.rawValue(MPSGraphFFTScalingMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphFFTScalingMode) -> UInt", { $0.rawValue } as @Sendable (MPSGraphFFTScalingMode) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphLossReductionType.rawValue(MPSGraphLossReductionType)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphLossReductionType) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphLossReductionType) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphNonMaximumSuppressionCoordinateMode.rawValue(MPSGraphNonMaximumSuppressionCoordinateMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphNonMaximumSuppressionCoordinateMode) -> UInt", { $0.rawValue } as @Sendable (MPSGraphNonMaximumSuppressionCoordinateMode) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphOptimization.rawValue(MPSGraphOptimization)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphOptimization) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphOptimization) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphOptimizationProfile.rawValue(MPSGraphOptimizationProfile)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphOptimizationProfile) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphOptimizationProfile) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphOptions.rawValue(MPSGraphOptions)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphOptions) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphOptions) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphPaddingMode.rawValue(MPSGraphPaddingMode)", "Int", "{ $0.rawValue } as @Sendable (MPSGraphPaddingMode) -> Int", { $0.rawValue } as @Sendable (MPSGraphPaddingMode) -> Int)
        добавить("MetalPerformanceShadersGraph.MPSGraphPaddingStyle.rawValue(MPSGraphPaddingStyle)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphPaddingStyle) -> UInt", { $0.rawValue } as @Sendable (MPSGraphPaddingStyle) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphPoolingReturnIndicesMode.rawValue(MPSGraphPoolingReturnIndicesMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphPoolingReturnIndicesMode) -> UInt", { $0.rawValue } as @Sendable (MPSGraphPoolingReturnIndicesMode) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphRNNActivation.rawValue(MPSGraphRNNActivation)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphRNNActivation) -> UInt", { $0.rawValue } as @Sendable (MPSGraphRNNActivation) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphRandomDistribution.rawValue(MPSGraphRandomDistribution)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphRandomDistribution) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphRandomDistribution) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphRandomNormalSamplingMethod.rawValue(MPSGraphRandomNormalSamplingMethod)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphRandomNormalSamplingMethod) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphRandomNormalSamplingMethod) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphReducedPrecisionFastMath.rawValue(MPSGraphReducedPrecisionFastMath)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphReducedPrecisionFastMath) -> UInt", { $0.rawValue } as @Sendable (MPSGraphReducedPrecisionFastMath) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphReductionMode.rawValue(MPSGraphReductionMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphReductionMode) -> UInt", { $0.rawValue } as @Sendable (MPSGraphReductionMode) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphResizeMode.rawValue(MPSGraphResizeMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphResizeMode) -> UInt", { $0.rawValue } as @Sendable (MPSGraphResizeMode) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphResizeNearestRoundingMode.rawValue(MPSGraphResizeNearestRoundingMode)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphResizeNearestRoundingMode) -> UInt", { $0.rawValue } as @Sendable (MPSGraphResizeNearestRoundingMode) -> UInt)
        добавить("MetalPerformanceShadersGraph.MPSGraphScatterMode.rawValue(MPSGraphScatterMode)", "Int", "{ $0.rawValue } as @Sendable (MPSGraphScatterMode) -> Int", { $0.rawValue } as @Sendable (MPSGraphScatterMode) -> Int)
        добавить("MetalPerformanceShadersGraph.MPSGraphSparseStorageType.rawValue(MPSGraphSparseStorageType)", "UInt64", "{ $0.rawValue } as @Sendable (MPSGraphSparseStorageType) -> UInt64", { $0.rawValue } as @Sendable (MPSGraphSparseStorageType) -> UInt64)
        добавить("MetalPerformanceShadersGraph.MPSGraphTensorNamedDataLayout.rawValue(MPSGraphTensorNamedDataLayout)", "UInt", "{ $0.rawValue } as @Sendable (MPSGraphTensorNamedDataLayout) -> UInt", { $0.rawValue } as @Sendable (MPSGraphTensorNamedDataLayout) -> UInt)
    }
}
#endif
