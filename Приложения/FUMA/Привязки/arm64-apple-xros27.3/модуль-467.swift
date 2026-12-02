// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func модуль467() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("RealityKit.MeshResource.init(from:ARKit.MeshAnchor) async throws", "RealityKit.MeshResource", "{ try await RealityKit.MeshResource(from: $0) } as @Sendable (ARKit.MeshAnchor) async throws -> RealityKit.MeshResource", { try await RealityKit.MeshResource(from: $0) } as @Sendable (ARKit.MeshAnchor) async throws -> RealityKit.MeshResource, зависимости: ["ARKit"])
        добавитьОжидание("RealityKit.MeshResource.init(from:ARKit.PlaneAnchor) async throws", "RealityKit.MeshResource", "{ try await RealityKit.MeshResource(from: $0) } as @Sendable (ARKit.PlaneAnchor) async throws -> RealityKit.MeshResource", { try await RealityKit.MeshResource(from: $0) } as @Sendable (ARKit.PlaneAnchor) async throws -> RealityKit.MeshResource, зависимости: ["ARKit"])
    }
}
