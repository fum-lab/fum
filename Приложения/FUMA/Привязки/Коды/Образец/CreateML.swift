// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CreateML
import Foundation

@MainActor func примерCreateML(_ числа: inout [String: String]) {
    числа["CreateML.MLActionClassifier.VideoAugmentationOptions.init(rawValue:Int)"] = String(MLActionClassifier.VideoAugmentationOptions.horizontalFlip.rawValue as Int)
    числа["CreateML.MLHandActionClassifier.VideoAugmentationOptions.init(rawValue:Int)"] = String(MLHandActionClassifier.VideoAugmentationOptions.dropFrames.rawValue as Int)
    числа["CreateML.MLHandPoseClassifier.ImageAugmentationOptions.init(rawValue:Int)"] = String(MLHandPoseClassifier.ImageAugmentationOptions.horizontallyFlip.rawValue as Int)
    числа["CreateML.MLImageClassifier.ImageAugmentationOptions.init(rawValue:Int)"] = String(MLImageClassifier.ImageAugmentationOptions.blur.rawValue as Int)
}
