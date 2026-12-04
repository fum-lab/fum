// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalPerformanceShaders

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6e189858e889bdac80326538_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalPerformanceShaders.MPSCNNConvolution.neuron(MPSCNNConvolution)", "MPSCNNNeuron?", "{ $0.neuron } as @MainActor @Sendable (MPSCNNConvolution) -> MPSCNNNeuron?", { $0.neuron } as @MainActor @Sendable (MPSCNNConvolution) -> MPSCNNNeuron?, главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSCNNConvolutionDescriptor.init(kernelWidth:Int,kernelHeight:Int,inputFeatureChannels:Int,outputFeatureChannels:Int,neuronFilter:MPSCNNNeuron?)", "MPSCNNConvolutionDescriptor", "{ MPSCNNConvolutionDescriptor(kernelWidth: $0, kernelHeight: $1, inputFeatureChannels: $2, outputFeatureChannels: $3, neuronFilter: $4) } as @MainActor @Sendable (Int, Int, Int, Int, MPSCNNNeuron?) -> MPSCNNConvolutionDescriptor", { MPSCNNConvolutionDescriptor(kernelWidth: $0, kernelHeight: $1, inputFeatureChannels: $2, outputFeatureChannels: $3, neuronFilter: $4) } as @MainActor @Sendable (Int, Int, Int, Int, MPSCNNNeuron?) -> MPSCNNConvolutionDescriptor, главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSCNNConvolutionDescriptor.neuron(MPSCNNConvolutionDescriptor)", "MPSCNNNeuron?", "{ $0.neuron } as @MainActor @Sendable (MPSCNNConvolutionDescriptor) -> MPSCNNNeuron?", { $0.neuron } as @MainActor @Sendable (MPSCNNConvolutionDescriptor) -> MPSCNNNeuron?, главныйАктор: true)
        добавитьИзменение("MetalPerformanceShaders.MPSCNNConvolutionDescriptor.neuron(MPSCNNConvolutionDescriptor,MPSCNNNeuron?) set", "Void", "{ $0.neuron = $1 } as @MainActor @Sendable (inout MPSCNNConvolutionDescriptor, MPSCNNNeuron?) -> Void", { $0.neuron = $1 } as @MainActor @Sendable (inout MPSCNNConvolutionDescriptor, MPSCNNNeuron?) -> Void, главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSCNNConvolutionFlags.none()", "MPSCNNConvolutionFlags", "{ MPSCNNConvolutionFlags.none } as @Sendable () -> MPSCNNConvolutionFlags", { MPSCNNConvolutionFlags.none } as @Sendable () -> MPSCNNConvolutionFlags)
        добавить("MetalPerformanceShaders.MPSMatrixDescriptor.init(dimensions:Int,columns:Int,rowBytes:Int,dataType:MPSDataType)", "MPSMatrixDescriptor", "{ MPSMatrixDescriptor(dimensions: $0, columns: $1, rowBytes: $2, dataType: $3) } as @MainActor @Sendable (Int, Int, Int, MPSDataType) -> MPSMatrixDescriptor", { MPSMatrixDescriptor(dimensions: $0, columns: $1, rowBytes: $2, dataType: $3) } as @MainActor @Sendable (Int, Int, Int, MPSDataType) -> MPSMatrixDescriptor, главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSMatrixDescriptor.rowBytes(fromColumns:Int,dataType:MPSDataType)", "Int", "{ MPSMatrixDescriptor.rowBytes(fromColumns: $0, dataType: $1) } as @Sendable (Int, MPSDataType) -> Int", { MPSMatrixDescriptor.rowBytes(fromColumns: $0, dataType: $1) } as @Sendable (Int, MPSDataType) -> Int)
        добавить("MetalPerformanceShaders.MPSMatrixRandomDistributionDescriptor.default()", "MPSMatrixRandomDistributionDescriptor", "{ MPSMatrixRandomDistributionDescriptor.`default`() } as @MainActor @Sendable () -> MPSMatrixRandomDistributionDescriptor", { MPSMatrixRandomDistributionDescriptor.`default`() } as @MainActor @Sendable () -> MPSMatrixRandomDistributionDescriptor, главныйАктор: true)
    }
}
#endif
