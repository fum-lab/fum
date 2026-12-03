// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreML
import Foundation

@MainActor func примерCoreML(_ значения: inout [String: String]) {
    значения["CoreML.MLComputeUnits.init(rawValue:Int)"] = String(MLComputeUnits.all.rawValue as Int)
    значения["CoreML.MLFeatureType.init(rawValue:Int)"] = String(MLFeatureType.dictionary.rawValue as Int)
    значения["CoreML.MLFeatureValue.ImageOption.init(rawValue:String)"] = String(MLFeatureValue.ImageOption.cropAndScale.rawValue as String)
    значения["CoreML.MLImageSizeConstraintType.init(rawValue:Int)"] = String(MLImageSizeConstraintType.enumerated.rawValue as Int)
    значения["CoreML.MLModelError.Code.init(rawValue:Int)"] = String(MLModelError.Code.customLayer.rawValue as Int)
    значения["CoreML.MLModelMetadataKey.init(rawValue:String)"] = String(MLModelMetadataKey.author.rawValue as String)
    значения["CoreML.MLMultiArrayDataType.init(rawValue:Int)"] = String(MLMultiArrayDataType.double.rawValue as Int)
    значения["CoreML.MLMultiArrayShapeConstraintType.init(rawValue:Int)"] = String(MLMultiArrayShapeConstraintType.enumerated.rawValue as Int)
    значения["CoreML.MLOptimizationHints.ReshapeFrequency.init(rawValue:Int)"] = String(MLOptimizationHints.ReshapeFrequency.frequent.rawValue as Int)
    значения["CoreML.MLOptimizationHints.SpecializationStrategy.init(rawValue:Int)"] = String(MLOptimizationHints.SpecializationStrategy.fastPrediction.rawValue as Int)
    значения["CoreML.MLTaskState.init(rawValue:Int)"] = String(MLTaskState.cancelling.rawValue as Int)
    значения["CoreML.MLUpdateProgressEvent.init(rawValue:Int)"] = String(MLUpdateProgressEvent.epochEnd.rawValue as Int)
}
