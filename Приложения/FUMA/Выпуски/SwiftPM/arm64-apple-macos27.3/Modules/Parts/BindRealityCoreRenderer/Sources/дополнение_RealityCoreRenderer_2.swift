// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_RealityCoreRenderer_2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityCoreRenderer.LowLevelMaterialResource.GeometryModifier.Descriptor.constantValues(LowLevelMaterialResource.GeometryModifier.Descriptor)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (LowLevelMaterialResource.GeometryModifier.Descriptor) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (LowLevelMaterialResource.GeometryModifier.Descriptor) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавитьИзменение("RealityCoreRenderer.LowLevelMaterialResource.GeometryModifier.Descriptor.constantValues(LowLevelMaterialResource.GeometryModifier.Descriptor,Metal.MTLFunctionConstantValues) set", "Void", "{ $0.constantValues = $1 } as @MainActor @Sendable (inout LowLevelMaterialResource.GeometryModifier.Descriptor, Metal.MTLFunctionConstantValues) -> Void", { $0.constantValues = $1 } as @MainActor @Sendable (inout LowLevelMaterialResource.GeometryModifier.Descriptor, Metal.MTLFunctionConstantValues) -> Void, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityCoreRenderer.LowLevelMaterialResource.SurfaceShader.Descriptor.constantValues(LowLevelMaterialResource.SurfaceShader.Descriptor)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (LowLevelMaterialResource.SurfaceShader.Descriptor) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (LowLevelMaterialResource.SurfaceShader.Descriptor) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавитьИзменение("RealityCoreRenderer.LowLevelMaterialResource.SurfaceShader.Descriptor.constantValues(LowLevelMaterialResource.SurfaceShader.Descriptor,Metal.MTLFunctionConstantValues) set", "Void", "{ $0.constantValues = $1 } as @MainActor @Sendable (inout LowLevelMaterialResource.SurfaceShader.Descriptor, Metal.MTLFunctionConstantValues) -> Void", { $0.constantValues = $1 } as @MainActor @Sendable (inout LowLevelMaterialResource.SurfaceShader.Descriptor, Metal.MTLFunctionConstantValues) -> Void, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
    }
}
#endif
