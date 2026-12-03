// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import MetalPerformanceShaders

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd7a0a4e2c59573b6997e6ddf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalPerformanceShaders.MPSCommandBuffer.logs(MPSCommandBuffer)", "Metal.MTLLogContainer", "{ $0.logs } as @MainActor @Sendable (MPSCommandBuffer) -> Metal.MTLLogContainer", { $0.logs } as @MainActor @Sendable (MPSCommandBuffer) -> Metal.MTLLogContainer, зависимости: ["Metal"], главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSFColorConversion.descriptorFor1DTexture1(MPSFColorConversion)", "Metal.MTLTextureDescriptor?", "{ $0.descriptorFor1DTexture1() } as @MainActor @Sendable (MPSFColorConversion) -> Metal.MTLTextureDescriptor?", { $0.descriptorFor1DTexture1() } as @MainActor @Sendable (MPSFColorConversion) -> Metal.MTLTextureDescriptor?, зависимости: ["Metal"], главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSFColorConversion.descriptorFor3DTexture1(MPSFColorConversion)", "Metal.MTLTextureDescriptor?", "{ $0.descriptorFor3DTexture1() } as @MainActor @Sendable (MPSFColorConversion) -> Metal.MTLTextureDescriptor?", { $0.descriptorFor3DTexture1() } as @MainActor @Sendable (MPSFColorConversion) -> Metal.MTLTextureDescriptor?, зависимости: ["Metal"], главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSFColorConversion.descriptorFor3DTexture2(MPSFColorConversion)", "Metal.MTLTextureDescriptor?", "{ $0.descriptorFor3DTexture2() } as @MainActor @Sendable (MPSFColorConversion) -> Metal.MTLTextureDescriptor?", { $0.descriptorFor3DTexture2() } as @MainActor @Sendable (MPSFColorConversion) -> Metal.MTLTextureDescriptor?, зависимости: ["Metal"], главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSStateResourceList.appendTexture(MPSStateResourceList,Metal.MTLTextureDescriptor)", "Void", "{ $0.appendTexture($1) } as @MainActor @Sendable (MPSStateResourceList, Metal.MTLTextureDescriptor) -> Void", { $0.appendTexture($1) } as @MainActor @Sendable (MPSStateResourceList, Metal.MTLTextureDescriptor) -> Void, зависимости: ["Metal"], главныйАктор: true)
    }
}
#endif
