// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import MetalKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б29d72ca50d0195c6c01a3c68_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKView.currentMTL4RenderPassDescriptor(MTKView)", "Metal.MTL4RenderPassDescriptor?", "{ $0.currentMTL4RenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTL4RenderPassDescriptor?", { $0.currentMTL4RenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTL4RenderPassDescriptor?, зависимости: ["Metal"], главныйАктор: true)
    }
}
#endif
