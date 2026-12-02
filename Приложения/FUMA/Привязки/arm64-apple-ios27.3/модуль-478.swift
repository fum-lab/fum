// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import MetalKit

extension КаталогAPI {
    mutating func модуль478() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKView.currentMTL4RenderPassDescriptor(MTKView)", "Metal.MTL4RenderPassDescriptor?", "{ $0.currentMTL4RenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTL4RenderPassDescriptor?", { $0.currentMTL4RenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTL4RenderPassDescriptor?, зависимости: ["Metal"], главныйАктор: true)
        добавить("MetalKit.MTKView.currentRenderPassDescriptor(MTKView)", "Metal.MTLRenderPassDescriptor?", "{ $0.currentRenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTLRenderPassDescriptor?", { $0.currentRenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTLRenderPassDescriptor?, зависимости: ["Metal"], главныйАктор: true)
    }
}
