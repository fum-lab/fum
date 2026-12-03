// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Vision

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыVision() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Vision.VNBarcodeCompositeType.rawValue(VNBarcodeCompositeType)", "Int", "{ $0.rawValue } as @Sendable (VNBarcodeCompositeType) -> Int", { $0.rawValue } as @Sendable (VNBarcodeCompositeType) -> Int)
        добавить("Vision.VNChirality.rawValue(VNChirality)", "Int", "{ $0.rawValue } as @Sendable (VNChirality) -> Int", { $0.rawValue } as @Sendable (VNChirality) -> Int)
        добавить("Vision.VNElementType.rawValue(VNElementType)", "UInt", "{ $0.rawValue } as @Sendable (VNElementType) -> UInt", { $0.rawValue } as @Sendable (VNElementType) -> UInt)
        добавить("Vision.VNErrorCode.rawValue(VNErrorCode)", "Int", "{ $0.rawValue } as @Sendable (VNErrorCode) -> Int", { $0.rawValue } as @Sendable (VNErrorCode) -> Int)
        добавить("Vision.VNGenerateOpticalFlowRequest.ComputationAccuracy.rawValue(VNGenerateOpticalFlowRequest.ComputationAccuracy)", "UInt", "{ $0.rawValue } as @Sendable (VNGenerateOpticalFlowRequest.ComputationAccuracy) -> UInt", { $0.rawValue } as @Sendable (VNGenerateOpticalFlowRequest.ComputationAccuracy) -> UInt)
        добавить("Vision.VNGeneratePersonSegmentationRequest.QualityLevel.rawValue(VNGeneratePersonSegmentationRequest.QualityLevel)", "UInt", "{ $0.rawValue } as @Sendable (VNGeneratePersonSegmentationRequest.QualityLevel) -> UInt", { $0.rawValue } as @Sendable (VNGeneratePersonSegmentationRequest.QualityLevel) -> UInt)
        добавить("Vision.VNHumanBodyPose3DObservation.HeightEstimation.rawValue(VNHumanBodyPose3DObservation.HeightEstimation)", "Int", "{ $0.rawValue } as @Sendable (VNHumanBodyPose3DObservation.HeightEstimation) -> Int", { $0.rawValue } as @Sendable (VNHumanBodyPose3DObservation.HeightEstimation) -> Int)
        добавить("Vision.VNImageCropAndScaleOption.rawValue(VNImageCropAndScaleOption)", "UInt", "{ $0.rawValue } as @Sendable (VNImageCropAndScaleOption) -> UInt", { $0.rawValue } as @Sendable (VNImageCropAndScaleOption) -> UInt)
        добавить("Vision.VNPointsClassification.rawValue(VNPointsClassification)", "Int", "{ $0.rawValue } as @Sendable (VNPointsClassification) -> Int", { $0.rawValue } as @Sendable (VNPointsClassification) -> Int)
        добавить("Vision.VNRequestFaceLandmarksConstellation.rawValue(VNRequestFaceLandmarksConstellation)", "UInt", "{ $0.rawValue } as @Sendable (VNRequestFaceLandmarksConstellation) -> UInt", { $0.rawValue } as @Sendable (VNRequestFaceLandmarksConstellation) -> UInt)
        добавить("Vision.VNRequestTextRecognitionLevel.rawValue(VNRequestTextRecognitionLevel)", "Int", "{ $0.rawValue } as @Sendable (VNRequestTextRecognitionLevel) -> Int", { $0.rawValue } as @Sendable (VNRequestTextRecognitionLevel) -> Int)
        добавить("Vision.VNRequestTrackingLevel.rawValue(VNRequestTrackingLevel)", "UInt", "{ $0.rawValue } as @Sendable (VNRequestTrackingLevel) -> UInt", { $0.rawValue } as @Sendable (VNRequestTrackingLevel) -> UInt)
        добавить("Vision.VNTrackOpticalFlowRequest.ComputationAccuracy.rawValue(VNTrackOpticalFlowRequest.ComputationAccuracy)", "UInt", "{ $0.rawValue } as @Sendable (VNTrackOpticalFlowRequest.ComputationAccuracy) -> UInt", { $0.rawValue } as @Sendable (VNTrackOpticalFlowRequest.ComputationAccuracy) -> UInt)
    }
}
#endif
