// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalKit
import ModelIO

extension КаталогAPI {
    mutating func модуль521() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKMesh.vertexDescriptor(MTKMesh)", "ModelIO.MDLVertexDescriptor", "{ $0.vertexDescriptor } as @MainActor @Sendable (MTKMesh) -> ModelIO.MDLVertexDescriptor", { $0.vertexDescriptor } as @MainActor @Sendable (MTKMesh) -> ModelIO.MDLVertexDescriptor, зависимости: ["ModelIO"], главныйАктор: true)
    }
}
