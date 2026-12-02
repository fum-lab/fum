// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import RealityKit

extension КаталогAPI {
    mutating func бd58c79f41edd15b94fd70e59() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.LowLevelTexture.Descriptor.init(Metal.MTLTextureDescriptor)", "LowLevelTexture.Descriptor", "{ LowLevelTexture.Descriptor($0) } as @MainActor @Sendable (Metal.MTLTextureDescriptor) -> LowLevelTexture.Descriptor", { LowLevelTexture.Descriptor($0) } as @MainActor @Sendable (Metal.MTLTextureDescriptor) -> LowLevelTexture.Descriptor, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.MaterialParameters.Texture.Sampler.init(Metal.MTLSamplerDescriptor)", "MaterialParameters.Texture.Sampler", "{ MaterialParameters.Texture.Sampler($0) } as @MainActor @Sendable (Metal.MTLSamplerDescriptor) -> MaterialParameters.Texture.Sampler", { MaterialParameters.Texture.Sampler($0) } as @MainActor @Sendable (Metal.MTLSamplerDescriptor) -> MaterialParameters.Texture.Sampler, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.PortalMaterial.Program.Descriptor.constantValues(PortalMaterial.Program.Descriptor)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (PortalMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (PortalMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.ShaderGraphMaterial.Program.Descriptor.constantValues(ShaderGraphMaterial.Program.Descriptor)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (ShaderGraphMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (ShaderGraphMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
    }
}
