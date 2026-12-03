// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreML
import Foundation
@MainActor func часть6453(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLComputeUnits.all()", { MLComputeUnits.all } as @Sendable () -> MLComputeUnits)
    } else {
        try обработать("CoreML.MLComputeUnits.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLComputeUnits.rawValue(MLComputeUnits)", { $0.rawValue } as @Sendable (MLComputeUnits) -> Int)
    } else {
        try обработать("CoreML.MLComputeUnits.rawValue(MLComputeUnits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6456(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLComputeUnits.init(rawValue:Int)", { MLComputeUnits(rawValue: $0) } as @Sendable (Int) -> MLComputeUnits?)
    } else {
        try обработать("CoreML.MLComputeUnits.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLComputeUnits.rawValue(MLComputeUnits)", { $0.rawValue } as @Sendable (MLComputeUnits) -> Int)
    } else {
        try обработать("CoreML.MLComputeUnits.rawValue(MLComputeUnits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6459(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureType.dictionary()", { MLFeatureType.dictionary } as @Sendable () -> MLFeatureType)
    } else {
        try обработать("CoreML.MLFeatureType.dictionary()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureType.rawValue(MLFeatureType)", { $0.rawValue } as @Sendable (MLFeatureType) -> Int)
    } else {
        try обработать("CoreML.MLFeatureType.rawValue(MLFeatureType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6462(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureType.init(rawValue:Int)", { MLFeatureType(rawValue: $0) } as @Sendable (Int) -> MLFeatureType?)
    } else {
        try обработать("CoreML.MLFeatureType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureType.rawValue(MLFeatureType)", { $0.rawValue } as @Sendable (MLFeatureType) -> Int)
    } else {
        try обработать("CoreML.MLFeatureType.rawValue(MLFeatureType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6465(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureValue.ImageOption.cropAndScale()", { MLFeatureValue.ImageOption.cropAndScale } as @Sendable () -> MLFeatureValue.ImageOption)
    } else {
        try обработать("CoreML.MLFeatureValue.ImageOption.cropAndScale()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureValue.ImageOption.rawValue(MLFeatureValue.ImageOption)", { $0.rawValue } as @Sendable (MLFeatureValue.ImageOption) -> String)
    } else {
        try обработать("CoreML.MLFeatureValue.ImageOption.rawValue(MLFeatureValue.ImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6468(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureValue.ImageOption.init(rawValue:String)", { MLFeatureValue.ImageOption(rawValue: $0) } as @Sendable (String) -> MLFeatureValue.ImageOption)
    } else {
        try обработать("CoreML.MLFeatureValue.ImageOption.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLFeatureValue.ImageOption.rawValue(MLFeatureValue.ImageOption)", { $0.rawValue } as @Sendable (MLFeatureValue.ImageOption) -> String)
    } else {
        try обработать("CoreML.MLFeatureValue.ImageOption.rawValue(MLFeatureValue.ImageOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6471(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLImageSizeConstraintType.enumerated()", { MLImageSizeConstraintType.enumerated } as @Sendable () -> MLImageSizeConstraintType)
    } else {
        try обработать("CoreML.MLImageSizeConstraintType.enumerated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLImageSizeConstraintType.rawValue(MLImageSizeConstraintType)", { $0.rawValue } as @Sendable (MLImageSizeConstraintType) -> Int)
    } else {
        try обработать("CoreML.MLImageSizeConstraintType.rawValue(MLImageSizeConstraintType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6474(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLImageSizeConstraintType.init(rawValue:Int)", { MLImageSizeConstraintType(rawValue: $0) } as @Sendable (Int) -> MLImageSizeConstraintType?)
    } else {
        try обработать("CoreML.MLImageSizeConstraintType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLImageSizeConstraintType.rawValue(MLImageSizeConstraintType)", { $0.rawValue } as @Sendable (MLImageSizeConstraintType) -> Int)
    } else {
        try обработать("CoreML.MLImageSizeConstraintType.rawValue(MLImageSizeConstraintType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6477(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelError.Code.customLayer()", { MLModelError.Code.customLayer } as @Sendable () -> MLModelError.Code)
    } else {
        try обработать("CoreML.MLModelError.Code.customLayer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelError.Code.rawValue(MLModelError.Code)", { $0.rawValue } as @Sendable (MLModelError.Code) -> Int)
    } else {
        try обработать("CoreML.MLModelError.Code.rawValue(MLModelError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelError.Code.init(rawValue:Int)", { MLModelError.Code(rawValue: $0) } as @Sendable (Int) -> MLModelError.Code?)
    } else {
        try обработать("CoreML.MLModelError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelError.Code.rawValue(MLModelError.Code)", { $0.rawValue } as @Sendable (MLModelError.Code) -> Int)
    } else {
        try обработать("CoreML.MLModelError.Code.rawValue(MLModelError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6483(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelMetadataKey.author()", { MLModelMetadataKey.author } as @Sendable () -> MLModelMetadataKey)
    } else {
        try обработать("CoreML.MLModelMetadataKey.author()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelMetadataKey.rawValue(MLModelMetadataKey)", { $0.rawValue } as @Sendable (MLModelMetadataKey) -> String)
    } else {
        try обработать("CoreML.MLModelMetadataKey.rawValue(MLModelMetadataKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6486(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelMetadataKey.init(rawValue:String)", { MLModelMetadataKey(rawValue: $0) } as @Sendable (String) -> MLModelMetadataKey)
    } else {
        try обработать("CoreML.MLModelMetadataKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLModelMetadataKey.rawValue(MLModelMetadataKey)", { $0.rawValue } as @Sendable (MLModelMetadataKey) -> String)
    } else {
        try обработать("CoreML.MLModelMetadataKey.rawValue(MLModelMetadataKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6489(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayDataType.double()", { MLMultiArrayDataType.double } as @Sendable () -> MLMultiArrayDataType)
    } else {
        try обработать("CoreML.MLMultiArrayDataType.double()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayDataType.rawValue(MLMultiArrayDataType)", { $0.rawValue } as @Sendable (MLMultiArrayDataType) -> Int)
    } else {
        try обработать("CoreML.MLMultiArrayDataType.rawValue(MLMultiArrayDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6492(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayDataType.init(rawValue:Int)", { MLMultiArrayDataType(rawValue: $0) } as @Sendable (Int) -> MLMultiArrayDataType?)
    } else {
        try обработать("CoreML.MLMultiArrayDataType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayDataType.rawValue(MLMultiArrayDataType)", { $0.rawValue } as @Sendable (MLMultiArrayDataType) -> Int)
    } else {
        try обработать("CoreML.MLMultiArrayDataType.rawValue(MLMultiArrayDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6495(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayShapeConstraintType.enumerated()", { MLMultiArrayShapeConstraintType.enumerated } as @Sendable () -> MLMultiArrayShapeConstraintType)
    } else {
        try обработать("CoreML.MLMultiArrayShapeConstraintType.enumerated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayShapeConstraintType.rawValue(MLMultiArrayShapeConstraintType)", { $0.rawValue } as @Sendable (MLMultiArrayShapeConstraintType) -> Int)
    } else {
        try обработать("CoreML.MLMultiArrayShapeConstraintType.rawValue(MLMultiArrayShapeConstraintType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6498(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayShapeConstraintType.init(rawValue:Int)", { MLMultiArrayShapeConstraintType(rawValue: $0) } as @Sendable (Int) -> MLMultiArrayShapeConstraintType?)
    } else {
        try обработать("CoreML.MLMultiArrayShapeConstraintType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLMultiArrayShapeConstraintType.rawValue(MLMultiArrayShapeConstraintType)", { $0.rawValue } as @Sendable (MLMultiArrayShapeConstraintType) -> Int)
    } else {
        try обработать("CoreML.MLMultiArrayShapeConstraintType.rawValue(MLMultiArrayShapeConstraintType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6501(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.ReshapeFrequency.frequent()", { MLOptimizationHints.ReshapeFrequency.frequent } as @Sendable () -> MLOptimizationHints.ReshapeFrequency)
    } else {
        try обработать("CoreML.MLOptimizationHints.ReshapeFrequency.frequent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.ReshapeFrequency.rawValue(MLOptimizationHints.ReshapeFrequency)", { $0.rawValue } as @Sendable (MLOptimizationHints.ReshapeFrequency) -> Int)
    } else {
        try обработать("CoreML.MLOptimizationHints.ReshapeFrequency.rawValue(MLOptimizationHints.ReshapeFrequency)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6504(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.ReshapeFrequency.init(rawValue:Int)", { MLOptimizationHints.ReshapeFrequency(rawValue: $0) } as @Sendable (Int) -> MLOptimizationHints.ReshapeFrequency?)
    } else {
        try обработать("CoreML.MLOptimizationHints.ReshapeFrequency.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.ReshapeFrequency.rawValue(MLOptimizationHints.ReshapeFrequency)", { $0.rawValue } as @Sendable (MLOptimizationHints.ReshapeFrequency) -> Int)
    } else {
        try обработать("CoreML.MLOptimizationHints.ReshapeFrequency.rawValue(MLOptimizationHints.ReshapeFrequency)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6507(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.SpecializationStrategy.fastPrediction()", { MLOptimizationHints.SpecializationStrategy.fastPrediction } as @Sendable () -> MLOptimizationHints.SpecializationStrategy)
    } else {
        try обработать("CoreML.MLOptimizationHints.SpecializationStrategy.fastPrediction()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.SpecializationStrategy.rawValue(MLOptimizationHints.SpecializationStrategy)", { $0.rawValue } as @Sendable (MLOptimizationHints.SpecializationStrategy) -> Int)
    } else {
        try обработать("CoreML.MLOptimizationHints.SpecializationStrategy.rawValue(MLOptimizationHints.SpecializationStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6510(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.SpecializationStrategy.init(rawValue:Int)", { MLOptimizationHints.SpecializationStrategy(rawValue: $0) } as @Sendable (Int) -> MLOptimizationHints.SpecializationStrategy?)
    } else {
        try обработать("CoreML.MLOptimizationHints.SpecializationStrategy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLOptimizationHints.SpecializationStrategy.rawValue(MLOptimizationHints.SpecializationStrategy)", { $0.rawValue } as @Sendable (MLOptimizationHints.SpecializationStrategy) -> Int)
    } else {
        try обработать("CoreML.MLOptimizationHints.SpecializationStrategy.rawValue(MLOptimizationHints.SpecializationStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6513(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLTaskState.cancelling()", { MLTaskState.cancelling } as @Sendable () -> MLTaskState)
    } else {
        try обработать("CoreML.MLTaskState.cancelling()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLTaskState.rawValue(MLTaskState)", { $0.rawValue } as @Sendable (MLTaskState) -> Int)
    } else {
        try обработать("CoreML.MLTaskState.rawValue(MLTaskState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6516(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLTaskState.init(rawValue:Int)", { MLTaskState(rawValue: $0) } as @Sendable (Int) -> MLTaskState?)
    } else {
        try обработать("CoreML.MLTaskState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLTaskState.rawValue(MLTaskState)", { $0.rawValue } as @Sendable (MLTaskState) -> Int)
    } else {
        try обработать("CoreML.MLTaskState.rawValue(MLTaskState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6519(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLUpdateProgressEvent.epochEnd()", { MLUpdateProgressEvent.epochEnd } as @Sendable () -> MLUpdateProgressEvent)
    } else {
        try обработать("CoreML.MLUpdateProgressEvent.epochEnd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLUpdateProgressEvent.rawValue(MLUpdateProgressEvent)", { $0.rawValue } as @Sendable (MLUpdateProgressEvent) -> Int)
    } else {
        try обработать("CoreML.MLUpdateProgressEvent.rawValue(MLUpdateProgressEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6522(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLUpdateProgressEvent.init(rawValue:Int)", { MLUpdateProgressEvent(rawValue: $0) } as @Sendable (Int) -> MLUpdateProgressEvent)
    } else {
        try обработать("CoreML.MLUpdateProgressEvent.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreML.MLUpdateProgressEvent.rawValue(MLUpdateProgressEvent)", { $0.rawValue } as @Sendable (MLUpdateProgressEvent) -> Int)
    } else {
        try обработать("CoreML.MLUpdateProgressEvent.rawValue(MLUpdateProgressEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
