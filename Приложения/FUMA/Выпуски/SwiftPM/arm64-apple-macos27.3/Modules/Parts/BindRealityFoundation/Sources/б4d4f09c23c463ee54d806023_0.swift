// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4d4f09c23c463ee54d806023_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.PointLightComponent.SurroundingsLight.!=(PointLightComponent.SurroundingsLight,PointLightComponent.SurroundingsLight)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (PointLightComponent.SurroundingsLight, PointLightComponent.SurroundingsLight) -> Bool", { $0 != $1 } as @MainActor @Sendable (PointLightComponent.SurroundingsLight, PointLightComponent.SurroundingsLight) -> Bool, импорт: "RealityKit", главныйАктор: true)
        добавить("RealityFoundation.PointLightComponent.SurroundingsLight.==(PointLightComponent.SurroundingsLight,PointLightComponent.SurroundingsLight)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (PointLightComponent.SurroundingsLight, PointLightComponent.SurroundingsLight) -> Bool", { $0 == $1 } as @MainActor @Sendable (PointLightComponent.SurroundingsLight, PointLightComponent.SurroundingsLight) -> Bool, импорт: "RealityKit", главныйАктор: true)
        добавить("RealityFoundation.PointLightComponent.SurroundingsLight.init()", "PointLightComponent.SurroundingsLight", "{ PointLightComponent.SurroundingsLight() } as @MainActor @Sendable () -> PointLightComponent.SurroundingsLight", { PointLightComponent.SurroundingsLight() } as @MainActor @Sendable () -> PointLightComponent.SurroundingsLight, импорт: "RealityKit", главныйАктор: true)
        добавить("RealityFoundation.PointLightComponent.SurroundingsLight.registerComponent()", "Void", "{ PointLightComponent.SurroundingsLight.registerComponent() } as @Sendable () -> Void", { PointLightComponent.SurroundingsLight.registerComponent() } as @Sendable () -> Void, импорт: "RealityKit")
        добавить("RealityFoundation.SpotLightComponent.SurroundingsLight.!=(SpotLightComponent.SurroundingsLight,SpotLightComponent.SurroundingsLight)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (SpotLightComponent.SurroundingsLight, SpotLightComponent.SurroundingsLight) -> Bool", { $0 != $1 } as @MainActor @Sendable (SpotLightComponent.SurroundingsLight, SpotLightComponent.SurroundingsLight) -> Bool, импорт: "RealityKit", главныйАктор: true)
        добавить("RealityFoundation.SpotLightComponent.SurroundingsLight.==(SpotLightComponent.SurroundingsLight,SpotLightComponent.SurroundingsLight)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (SpotLightComponent.SurroundingsLight, SpotLightComponent.SurroundingsLight) -> Bool", { $0 == $1 } as @MainActor @Sendable (SpotLightComponent.SurroundingsLight, SpotLightComponent.SurroundingsLight) -> Bool, импорт: "RealityKit", главныйАктор: true)
        добавить("RealityFoundation.SpotLightComponent.SurroundingsLight.init()", "SpotLightComponent.SurroundingsLight", "{ SpotLightComponent.SurroundingsLight() } as @MainActor @Sendable () -> SpotLightComponent.SurroundingsLight", { SpotLightComponent.SurroundingsLight() } as @MainActor @Sendable () -> SpotLightComponent.SurroundingsLight, импорт: "RealityKit", главныйАктор: true)
        добавить("RealityFoundation.SpotLightComponent.SurroundingsLight.registerComponent()", "Void", "{ SpotLightComponent.SurroundingsLight.registerComponent() } as @Sendable () -> Void", { SpotLightComponent.SurroundingsLight.registerComponent() } as @Sendable () -> Void, импорт: "RealityKit")
    }
}
#endif
