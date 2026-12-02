// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import MetalKit

extension КаталогAPI {
    mutating func модуль454() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKView.currentRenderPassDescriptor(MTKView)", "Metal.MTLRenderPassDescriptor?", "{ $0.currentRenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTLRenderPassDescriptor?", { $0.currentRenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTLRenderPassDescriptor?, зависимости: ["Metal"], главныйАктор: true)
    }
}
