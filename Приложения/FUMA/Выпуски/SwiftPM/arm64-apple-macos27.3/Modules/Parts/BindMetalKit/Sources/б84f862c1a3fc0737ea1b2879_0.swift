// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import MetalKit
import ModelIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б84f862c1a3fc0737ea1b2879_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKMetalVertexDescriptorFromModelIO(ModelIO.MDLVertexDescriptor)", "Metal.MTLVertexDescriptor?", "MetalKit.MTKMetalVertexDescriptorFromModelIO as @MainActor @Sendable (ModelIO.MDLVertexDescriptor) -> Metal.MTLVertexDescriptor?", MetalKit.MTKMetalVertexDescriptorFromModelIO as @MainActor @Sendable (ModelIO.MDLVertexDescriptor) -> Metal.MTLVertexDescriptor?, зависимости: ["Metal", "ModelIO"], главныйАктор: true)
        добавить("MetalKit.MTKMetalVertexDescriptorFromModelIOWithError(ModelIO.MDLVertexDescriptor) throws", "Metal.MTLVertexDescriptor?", "MetalKit.MTKMetalVertexDescriptorFromModelIOWithError as @MainActor @Sendable (ModelIO.MDLVertexDescriptor) throws -> Metal.MTLVertexDescriptor?", MetalKit.MTKMetalVertexDescriptorFromModelIOWithError as @MainActor @Sendable (ModelIO.MDLVertexDescriptor) throws -> Metal.MTLVertexDescriptor?, зависимости: ["Metal", "ModelIO"], главныйАктор: true)
        добавить("MetalKit.MTKModelIOVertexDescriptorFromMetal(Metal.MTLVertexDescriptor)", "ModelIO.MDLVertexDescriptor", "MetalKit.MTKModelIOVertexDescriptorFromMetal as @MainActor @Sendable (Metal.MTLVertexDescriptor) -> ModelIO.MDLVertexDescriptor", MetalKit.MTKModelIOVertexDescriptorFromMetal as @MainActor @Sendable (Metal.MTLVertexDescriptor) -> ModelIO.MDLVertexDescriptor, зависимости: ["Metal", "ModelIO"], главныйАктор: true)
        добавить("MetalKit.MTKModelIOVertexDescriptorFromMetalWithError(Metal.MTLVertexDescriptor) throws", "ModelIO.MDLVertexDescriptor", "MetalKit.MTKModelIOVertexDescriptorFromMetalWithError as @MainActor @Sendable (Metal.MTLVertexDescriptor) throws -> ModelIO.MDLVertexDescriptor", MetalKit.MTKModelIOVertexDescriptorFromMetalWithError as @MainActor @Sendable (Metal.MTLVertexDescriptor) throws -> ModelIO.MDLVertexDescriptor, зависимости: ["Metal", "ModelIO"], главныйАктор: true)
    }
}
#endif
