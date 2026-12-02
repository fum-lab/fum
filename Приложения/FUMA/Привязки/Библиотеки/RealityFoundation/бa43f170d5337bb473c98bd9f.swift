// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import RealityKit

extension КаталогAPI {
    mutating func бa43f170d5337bb473c98bd9f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.CustomMaterial.GeometryModifier.constantValues(CustomMaterial.GeometryModifier)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (CustomMaterial.GeometryModifier) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (CustomMaterial.GeometryModifier) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавитьИзменение("RealityFoundation.CustomMaterial.GeometryModifier.constantValues(CustomMaterial.GeometryModifier,Metal.MTLFunctionConstantValues) set", "Void", "{ $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.GeometryModifier, Metal.MTLFunctionConstantValues) -> Void", { $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.GeometryModifier, Metal.MTLFunctionConstantValues) -> Void, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавить("RealityFoundation.CustomMaterial.SurfaceShader.constantValues(CustomMaterial.SurfaceShader)", "Metal.MTLFunctionConstantValues", "{ $0.constantValues } as @MainActor @Sendable (CustomMaterial.SurfaceShader) -> Metal.MTLFunctionConstantValues", { $0.constantValues } as @MainActor @Sendable (CustomMaterial.SurfaceShader) -> Metal.MTLFunctionConstantValues, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
        добавитьИзменение("RealityFoundation.CustomMaterial.SurfaceShader.constantValues(CustomMaterial.SurfaceShader,Metal.MTLFunctionConstantValues) set", "Void", "{ $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.SurfaceShader, Metal.MTLFunctionConstantValues) -> Void", { $0.constantValues = $1 } as @MainActor @Sendable (inout CustomMaterial.SurfaceShader, Metal.MTLFunctionConstantValues) -> Void, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
    }
}
