// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Vision
import simd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdb5685728134f296d2680626_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.VNImagePointForFaceLandmarkPoint(simd.vector_float2,CGRect,Int,Int)", "CGPoint", "Vision.VNImagePointForFaceLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint", Vision.VNImagePointForFaceLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint, зависимости: ["simd"])
        добавить("Vision.VNNormalizedFaceBoundingBoxPointForLandmarkPoint(simd.vector_float2,CGRect,Int,Int)", "CGPoint", "Vision.VNNormalizedFaceBoundingBoxPointForLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint", Vision.VNNormalizedFaceBoundingBoxPointForLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint, зависимости: ["simd"])
    }
}
#endif
