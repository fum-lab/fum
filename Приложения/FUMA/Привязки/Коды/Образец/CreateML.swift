// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CreateML
import Foundation

@MainActor func примерCreateML(_ значения: inout [String: String]) {
    значения["CreateML.MLActionClassifier.VideoAugmentationOptions.init(rawValue:Int)"] = String(MLActionClassifier.VideoAugmentationOptions.horizontalFlip.rawValue as Int)
    значения["CreateML.MLHandActionClassifier.VideoAugmentationOptions.init(rawValue:Int)"] = String(MLHandActionClassifier.VideoAugmentationOptions.dropFrames.rawValue as Int)
    значения["CreateML.MLHandPoseClassifier.ImageAugmentationOptions.init(rawValue:Int)"] = String(MLHandPoseClassifier.ImageAugmentationOptions.horizontallyFlip.rawValue as Int)
    значения["CreateML.MLImageClassifier.ImageAugmentationOptions.init(rawValue:Int)"] = String(MLImageClassifier.ImageAugmentationOptions.blur.rawValue as Int)
    значения["CreateML.MLPhase.init(rawValue:String)"] = String(MLPhase.evaluating.rawValue as String)
    значения["CreateML.MLProgress.Metric.init(rawValue:String)"] = String(MLProgress.Metric.accuracy.rawValue as String)
    значения["CreateML.MLStyleTransfer.ModelParameters.ModelAlgorithmType.init(rawValue:String)"] = String(MLStyleTransfer.ModelParameters.ModelAlgorithmType.cnn.rawValue as String)
}
