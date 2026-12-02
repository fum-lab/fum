// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Vision
import simd

extension КаталогAPI {
    mutating func бdb5685728134f296d2680626() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.VNImagePointForFaceLandmarkPoint(simd.vector_float2,CGRect,Int,Int)", "CGPoint", "Vision.VNImagePointForFaceLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint", Vision.VNImagePointForFaceLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint, зависимости: ["simd"])
        добавить("Vision.VNNormalizedFaceBoundingBoxPointForLandmarkPoint(simd.vector_float2,CGRect,Int,Int)", "CGPoint", "Vision.VNNormalizedFaceBoundingBoxPointForLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint", Vision.VNNormalizedFaceBoundingBoxPointForLandmarkPoint as @Sendable (simd.vector_float2, CGRect, Int, Int) -> CGPoint, зависимости: ["simd"])
    }
}
