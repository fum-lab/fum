// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import ARKitCore
import Foundation

extension КаталогAPI {
    mutating func бe539efd8ea88641f20db58fe() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARCamera.trackingState(ARKitCore.ARCamera)", "ARCamera.TrackingState", "{ $0.trackingState } as @Sendable (ARKitCore.ARCamera) -> ARCamera.TrackingState", { $0.trackingState } as @Sendable (ARKitCore.ARCamera) -> ARCamera.TrackingState, зависимости: ["ARKitCore"])
        добавить("ARKit.ARFaceGeometry.triangleIndices(ARKitCore.ARFaceGeometry)", "[Int16]", "{ $0.triangleIndices } as @Sendable (ARKitCore.ARFaceGeometry) -> [Int16]", { $0.triangleIndices } as @Sendable (ARKitCore.ARFaceGeometry) -> [Int16], зависимости: ["ARKitCore"])
        добавить("ARKit.ARFaceGeometry.vertices(ARKitCore.ARFaceGeometry)", "[simd_float3]", "{ $0.vertices } as @Sendable (ARKitCore.ARFaceGeometry) -> [simd_float3]", { $0.vertices } as @Sendable (ARKitCore.ARFaceGeometry) -> [simd_float3], зависимости: ["ARKitCore"])
        добавить("ARKit.ARGeometryElement.subscript(ARKitCore.ARGeometryElement,Int)", "[Int32]", "{ $0[$1] } as @Sendable (ARKitCore.ARGeometryElement, Int) -> [Int32]", { $0[$1] } as @Sendable (ARKitCore.ARGeometryElement, Int) -> [Int32], зависимости: ["ARKitCore"])
        добавить("ARKit.ARPlaneAnchor.classification(ARKitCore.ARPlaneAnchor)", "ARPlaneAnchor.Classification", "{ $0.classification } as @Sendable (ARKitCore.ARPlaneAnchor) -> ARPlaneAnchor.Classification", { $0.classification } as @Sendable (ARKitCore.ARPlaneAnchor) -> ARPlaneAnchor.Classification, зависимости: ["ARKitCore"])
        добавить("ARKit.ARPlaneGeometry.boundaryVertices(ARKitCore.ARPlaneGeometry)", "[simd_float3]", "{ $0.boundaryVertices } as @Sendable (ARKitCore.ARPlaneGeometry) -> [simd_float3]", { $0.boundaryVertices } as @Sendable (ARKitCore.ARPlaneGeometry) -> [simd_float3], зависимости: ["ARKitCore"])
        добавить("ARKit.ARPlaneGeometry.triangleIndices(ARKitCore.ARPlaneGeometry)", "[Int16]", "{ $0.triangleIndices } as @Sendable (ARKitCore.ARPlaneGeometry) -> [Int16]", { $0.triangleIndices } as @Sendable (ARKitCore.ARPlaneGeometry) -> [Int16], зависимости: ["ARKitCore"])
        добавить("ARKit.ARPlaneGeometry.vertices(ARKitCore.ARPlaneGeometry)", "[simd_float3]", "{ $0.vertices } as @Sendable (ARKitCore.ARPlaneGeometry) -> [simd_float3]", { $0.vertices } as @Sendable (ARKitCore.ARPlaneGeometry) -> [simd_float3], зависимости: ["ARKitCore"])
        добавить("ARKit.ARPointCloud.identifiers(ARKitCore.ARPointCloud)", "[UInt64]", "{ $0.identifiers } as @Sendable (ARKitCore.ARPointCloud) -> [UInt64]", { $0.identifiers } as @Sendable (ARKitCore.ARPointCloud) -> [UInt64], зависимости: ["ARKitCore"])
        добавить("ARKit.ARPointCloud.points(ARKitCore.ARPointCloud)", "[simd_float3]", "{ $0.points } as @Sendable (ARKitCore.ARPointCloud) -> [simd_float3]", { $0.points } as @Sendable (ARKitCore.ARPointCloud) -> [simd_float3], зависимости: ["ARKitCore"])
        добавить("ARKit.ARSession.viewRotationAngle(ARKitCore.ARSession)", "CGFloat?", "{ $0.viewRotationAngle } as @MainActor @Sendable (ARKitCore.ARSession) -> CGFloat?", { $0.viewRotationAngle } as @MainActor @Sendable (ARKitCore.ARSession) -> CGFloat?, зависимости: ["ARKitCore"], главныйАктор: true)
        добавить("ARKit.ARSkeleton2D.jointLandmarks(ARKitCore.ARSkeleton2D)", "[simd_float2]", "{ $0.jointLandmarks } as @Sendable (ARKitCore.ARSkeleton2D) -> [simd_float2]", { $0.jointLandmarks } as @Sendable (ARKitCore.ARSkeleton2D) -> [simd_float2], зависимости: ["ARKitCore"])
        добавить("ARKit.ARSkeletonDefinition.parentIndices(ARKitCore.ARSkeletonDefinition)", "[Int]", "{ $0.parentIndices } as @Sendable (ARKitCore.ARSkeletonDefinition) -> [Int]", { $0.parentIndices } as @Sendable (ARKitCore.ARSkeletonDefinition) -> [Int], зависимости: ["ARKitCore"])
    }
}
