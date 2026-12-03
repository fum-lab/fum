// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalKit
import ModelIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3d551fe9c73dc383aeac9427_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKMesh.vertexDescriptor(MTKMesh)", "ModelIO.MDLVertexDescriptor", "{ $0.vertexDescriptor } as @MainActor @Sendable (MTKMesh) -> ModelIO.MDLVertexDescriptor", { $0.vertexDescriptor } as @MainActor @Sendable (MTKMesh) -> ModelIO.MDLVertexDescriptor, зависимости: ["ModelIO"], главныйАктор: true)
    }
}
#endif
