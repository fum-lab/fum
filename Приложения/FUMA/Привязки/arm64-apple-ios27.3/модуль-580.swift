// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import RealityKit

extension КаталогAPI {
    mutating func модуль580() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.CustomMaterial.GeometryModifier.constantValues(CustomMaterial.GeometryModifier)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (CustomMaterial.GeometryModifier) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (CustomMaterial.GeometryModifier) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавитьИзменение("RealityFoundation.CustomMaterial.GeometryModifier.constantValues(CustomMaterial.GeometryModifier,Metal.MTLFunctionConstantValues) set", "Void", "{ $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.GeometryModifier, Metal.MTLFunctionConstantValues) -> Void", { $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.GeometryModifier, Metal.MTLFunctionConstantValues) -> Void, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.CustomMaterial.SurfaceShader.constantValues(CustomMaterial.SurfaceShader)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (CustomMaterial.SurfaceShader) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (CustomMaterial.SurfaceShader) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавитьИзменение("RealityFoundation.CustomMaterial.SurfaceShader.constantValues(CustomMaterial.SurfaceShader,Metal.MTLFunctionConstantValues) set", "Void", "{ $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.SurfaceShader, Metal.MTLFunctionConstantValues) -> Void", { $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.SurfaceShader, Metal.MTLFunctionConstantValues) -> Void, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.LowLevelDeviceResource.init(sharedTextureHandle:Metal.MTLSharedTextureHandle) throws", "LowLevelDeviceResource", "{ try LowLevelDeviceResource(sharedTextureHandle: $0) } as @MainActor @Sendable (Metal.MTLSharedTextureHandle) throws -> LowLevelDeviceResource", { try LowLevelDeviceResource(sharedTextureHandle: $0) } as @MainActor @Sendable (Metal.MTLSharedTextureHandle) throws -> LowLevelDeviceResource, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.LowLevelTexture.Descriptor.init(Metal.MTLTextureDescriptor)", "LowLevelTexture.Descriptor", "{ LowLevelTexture.Descriptor($0) } as @MainActor @Sendable (Metal.MTLTextureDescriptor) -> LowLevelTexture.Descriptor", { LowLevelTexture.Descriptor($0) } as @MainActor @Sendable (Metal.MTLTextureDescriptor) -> LowLevelTexture.Descriptor, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.MaterialParameters.Texture.Sampler.init(Metal.MTLSamplerDescriptor)", "MaterialParameters.Texture.Sampler", "{ MaterialParameters.Texture.Sampler($0) } as @MainActor @Sendable (Metal.MTLSamplerDescriptor) -> MaterialParameters.Texture.Sampler", { MaterialParameters.Texture.Sampler($0) } as @MainActor @Sendable (Metal.MTLSamplerDescriptor) -> MaterialParameters.Texture.Sampler, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.PortalMaterial.Program.Descriptor.constantValues(PortalMaterial.Program.Descriptor)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (PortalMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (PortalMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.ShaderGraphMaterial.Program.Descriptor.constantValues(ShaderGraphMaterial.Program.Descriptor)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (ShaderGraphMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (ShaderGraphMaterial.Program.Descriptor) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
    }
}
