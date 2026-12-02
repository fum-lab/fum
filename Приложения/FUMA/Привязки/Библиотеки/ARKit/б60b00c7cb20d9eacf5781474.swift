// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation
import simd

extension КаталогAPI {
    mutating func б60b00c7cb20d9eacf5781474() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARFaceGeometry.textureCoordinates(ARFaceGeometry)", "[simd.vector_float2]", "{ $0.textureCoordinates } as @Sendable (ARFaceGeometry) -> [simd.vector_float2]", { $0.textureCoordinates } as @Sendable (ARFaceGeometry) -> [simd.vector_float2], зависимости: ["simd"])
        добавить("ARKit.ARPlaneGeometry.textureCoordinates(ARPlaneGeometry)", "[simd.vector_float2]", "{ $0.textureCoordinates } as @Sendable (ARPlaneGeometry) -> [simd.vector_float2]", { $0.textureCoordinates } as @Sendable (ARPlaneGeometry) -> [simd.vector_float2], зависимости: ["simd"])
    }
}
