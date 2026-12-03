// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Vision

@MainActor func примерVision(_ числа: inout [String: String]) {
    числа["Vision.VNBarcodeCompositeType.init(rawValue:Int)"] = String(VNBarcodeCompositeType.gs1TypeA.rawValue as Int)
    числа["Vision.VNChirality.init(rawValue:Int)"] = String(VNChirality.left.rawValue as Int)
    числа["Vision.VNElementType.init(rawValue:UInt)"] = String(VNElementType.double.rawValue as UInt)
    числа["Vision.VNErrorCode.init(rawValue:Int)"] = String(VNErrorCode.OK.rawValue as Int)
    числа["Vision.VNGenerateOpticalFlowRequest.ComputationAccuracy.init(rawValue:UInt)"] = String(VNGenerateOpticalFlowRequest.ComputationAccuracy.high.rawValue as UInt)
    числа["Vision.VNGeneratePersonSegmentationRequest.QualityLevel.init(rawValue:UInt)"] = String(VNGeneratePersonSegmentationRequest.QualityLevel.accurate.rawValue as UInt)
    числа["Vision.VNHumanBodyPose3DObservation.HeightEstimation.init(rawValue:Int)"] = String(VNHumanBodyPose3DObservation.HeightEstimation.measured.rawValue as Int)
    числа["Vision.VNImageCropAndScaleOption.init(rawValue:UInt)"] = String(VNImageCropAndScaleOption.centerCrop.rawValue as UInt)
    числа["Vision.VNPointsClassification.init(rawValue:Int)"] = String(VNPointsClassification.closedPath.rawValue as Int)
    числа["Vision.VNRequestFaceLandmarksConstellation.init(rawValue:UInt)"] = String(VNRequestFaceLandmarksConstellation.constellation65Points.rawValue as UInt)
    числа["Vision.VNRequestTextRecognitionLevel.init(rawValue:Int)"] = String(VNRequestTextRecognitionLevel.accurate.rawValue as Int)
    числа["Vision.VNRequestTrackingLevel.init(rawValue:UInt)"] = String(VNRequestTrackingLevel.accurate.rawValue as UInt)
    числа["Vision.VNTrackOpticalFlowRequest.ComputationAccuracy.init(rawValue:UInt)"] = String(VNTrackOpticalFlowRequest.ComputationAccuracy.high.rawValue as UInt)
}
