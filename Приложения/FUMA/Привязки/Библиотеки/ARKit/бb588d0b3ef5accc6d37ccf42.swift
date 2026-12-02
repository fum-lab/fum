// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import ARKitCore
import Foundation
import simd

extension КаталогAPI {
    mutating func бb588d0b3ef5accc6d37ccf42() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARFaceGeometry.textureCoordinates(ARKitCore.ARFaceGeometry)", "[simd.vector_float2]", "{ $0.textureCoordinates } as @Sendable (ARKitCore.ARFaceGeometry) -> [simd.vector_float2]", { $0.textureCoordinates } as @Sendable (ARKitCore.ARFaceGeometry) -> [simd.vector_float2], зависимости: ["ARKitCore", "simd"])
        добавить("ARKit.ARPlaneGeometry.textureCoordinates(ARKitCore.ARPlaneGeometry)", "[simd.vector_float2]", "{ $0.textureCoordinates } as @Sendable (ARKitCore.ARPlaneGeometry) -> [simd.vector_float2]", { $0.textureCoordinates } as @Sendable (ARKitCore.ARPlaneGeometry) -> [simd.vector_float2], зависимости: ["ARKitCore", "simd"])
    }
}
