// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import MetalKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9e2edb4520a0cf254908c45c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKView.currentRenderPassDescriptor(MTKView)", "Metal.MTLRenderPassDescriptor?", "{ $0.currentRenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTLRenderPassDescriptor?", { $0.currentRenderPassDescriptor } as @MainActor @Sendable (MTKView) -> Metal.MTLRenderPassDescriptor?, зависимости: ["Metal"], главныйАктор: true)
    }
}
#endif
