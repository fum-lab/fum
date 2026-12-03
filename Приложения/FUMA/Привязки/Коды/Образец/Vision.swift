// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Vision

@MainActor func примерVision(_ значения: inout [String: String]) {
    значения["Vision.AnimalBodyPoseObservation.JointName.init(rawValue:String)"] = String(AnimalBodyPoseObservation.JointName.leftBackElbow.rawValue as String)
    значения["Vision.AnimalBodyPoseObservation.JointsGroupName.init(rawValue:String)"] = String(AnimalBodyPoseObservation.JointsGroupName.forelegs.rawValue as String)
    значения["Vision.HumanBodyPose3DObservation.JointName.init(rawValue:String)"] = String(HumanBodyPose3DObservation.JointName.centerHead.rawValue as String)
    значения["Vision.HumanBodyPose3DObservation.JointsGroupName.init(rawValue:String)"] = String(HumanBodyPose3DObservation.JointsGroupName.head.rawValue as String)
    значения["Vision.HumanBodyPoseObservation.JointName.init(rawValue:String)"] = String(HumanBodyPoseObservation.JointName.leftAnkle.rawValue as String)
    значения["Vision.HumanBodyPoseObservation.JointsGroupName.init(rawValue:String)"] = String(HumanBodyPoseObservation.JointsGroupName.face.rawValue as String)
    значения["Vision.HumanHandPoseObservation.JointName.init(rawValue:String)"] = String(HumanHandPoseObservation.JointName.indexDIP.rawValue as String)
    значения["Vision.HumanHandPoseObservation.JointsGroupName.init(rawValue:String)"] = String(HumanHandPoseObservation.JointsGroupName.indexFinger.rawValue as String)
    значения["Vision.RecognizeAnimalsRequest.Animal.init(rawValue:String)"] = String(RecognizeAnimalsRequest.Animal.cat.rawValue as String)
    значения["Vision.RecognizeAnimalsRequest.Identifier.init(rawValue:String)"] = String(RecognizeAnimalsRequest.Identifier.cat.rawValue as String)
    значения["Vision.VNAnimalIdentifier.init(rawValue:String)"] = String(VNAnimalIdentifier.cat.rawValue as String)
    значения["Vision.VNBarcodeCompositeType.init(rawValue:Int)"] = String(VNBarcodeCompositeType.gs1TypeA.rawValue as Int)
    значения["Vision.VNBarcodeSymbology.init(rawValue:String)"] = String(VNBarcodeSymbology.aztec.rawValue as String)
    значения["Vision.VNChirality.init(rawValue:Int)"] = String(VNChirality.left.rawValue as Int)
    значения["Vision.VNComputeStage.init(rawValue:String)"] = String(VNComputeStage.main.rawValue as String)
    значения["Vision.VNElementType.init(rawValue:UInt)"] = String(VNElementType.double.rawValue as UInt)
    значения["Vision.VNErrorCode.init(rawValue:Int)"] = String(VNErrorCode.OK.rawValue as Int)
    значения["Vision.VNGenerateOpticalFlowRequest.ComputationAccuracy.init(rawValue:UInt)"] = String(VNGenerateOpticalFlowRequest.ComputationAccuracy.high.rawValue as UInt)
    значения["Vision.VNGeneratePersonSegmentationRequest.QualityLevel.init(rawValue:UInt)"] = String(VNGeneratePersonSegmentationRequest.QualityLevel.accurate.rawValue as UInt)
    значения["Vision.VNHumanBodyPose3DObservation.HeightEstimation.init(rawValue:Int)"] = String(VNHumanBodyPose3DObservation.HeightEstimation.measured.rawValue as Int)
    значения["Vision.VNImageCropAndScaleOption.init(rawValue:UInt)"] = String(VNImageCropAndScaleOption.centerCrop.rawValue as UInt)
    значения["Vision.VNImageOption.init(rawValue:String)"] = String(VNImageOption.cameraIntrinsics.rawValue as String)
    значения["Vision.VNPointsClassification.init(rawValue:Int)"] = String(VNPointsClassification.closedPath.rawValue as Int)
    значения["Vision.VNRecognizedPointGroupKey.init(rawValue:String)"] = String(VNRecognizedPointGroupKey.all.rawValue as String)
    значения["Vision.VNRecognizedPointKey.init(rawValue:String)"] = подобрать { (n: String) -> String? in VNRecognizedPointKey(rawValue: n).rawValue }
    значения["Vision.VNRequestFaceLandmarksConstellation.init(rawValue:UInt)"] = String(VNRequestFaceLandmarksConstellation.constellation65Points.rawValue as UInt)
    значения["Vision.VNRequestTextRecognitionLevel.init(rawValue:Int)"] = String(VNRequestTextRecognitionLevel.accurate.rawValue as Int)
    значения["Vision.VNRequestTrackingLevel.init(rawValue:UInt)"] = String(VNRequestTrackingLevel.accurate.rawValue as UInt)
    значения["Vision.VNTrackOpticalFlowRequest.ComputationAccuracy.init(rawValue:UInt)"] = String(VNTrackOpticalFlowRequest.ComputationAccuracy.high.rawValue as UInt)
}
