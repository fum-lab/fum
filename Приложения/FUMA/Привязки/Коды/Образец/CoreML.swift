// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreML
import Foundation

@MainActor func примерCoreML(_ числа: inout [String: String]) {
    числа["CoreML.MLComputeUnits.init(rawValue:Int)"] = String(MLComputeUnits.all.rawValue as Int)
    числа["CoreML.MLFeatureType.init(rawValue:Int)"] = String(MLFeatureType.dictionary.rawValue as Int)
    числа["CoreML.MLImageSizeConstraintType.init(rawValue:Int)"] = String(MLImageSizeConstraintType.enumerated.rawValue as Int)
    числа["CoreML.MLModelError.Code.init(rawValue:Int)"] = String(MLModelError.Code.customLayer.rawValue as Int)
    числа["CoreML.MLMultiArrayDataType.init(rawValue:Int)"] = String(MLMultiArrayDataType.double.rawValue as Int)
    числа["CoreML.MLMultiArrayShapeConstraintType.init(rawValue:Int)"] = String(MLMultiArrayShapeConstraintType.enumerated.rawValue as Int)
    числа["CoreML.MLOptimizationHints.ReshapeFrequency.init(rawValue:Int)"] = String(MLOptimizationHints.ReshapeFrequency.frequent.rawValue as Int)
    числа["CoreML.MLOptimizationHints.SpecializationStrategy.init(rawValue:Int)"] = String(MLOptimizationHints.SpecializationStrategy.fastPrediction.rawValue as Int)
    числа["CoreML.MLTaskState.init(rawValue:Int)"] = String(MLTaskState.cancelling.rawValue as Int)
    числа["CoreML.MLUpdateProgressEvent.init(rawValue:Int)"] = String(MLUpdateProgressEvent.epochEnd.rawValue as Int)
}
