// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_RealityCoreRenderer_1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityCoreRenderer.LowLevelRenderer.ColorMatch.init(workingColorSpace:CoreGraphics.CGColorSpace,targetColorSpace:CoreGraphics.CGColorSpace) throws", "LowLevelRenderer.ColorMatch", "{ try LowLevelRenderer.ColorMatch(workingColorSpace: $0, targetColorSpace: $1) } as @MainActor @Sendable (CoreGraphics.CGColorSpace, CoreGraphics.CGColorSpace) throws -> LowLevelRenderer.ColorMatch", { try LowLevelRenderer.ColorMatch(workingColorSpace: $0, targetColorSpace: $1) } as @MainActor @Sendable (CoreGraphics.CGColorSpace, CoreGraphics.CGColorSpace) throws -> LowLevelRenderer.ColorMatch, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("RealityCoreRenderer.LowLevelRenderer.setColorMatch(LowLevelRenderer,CoreGraphics.CGColorSpace) throws", "Void", "{ try $0.setColorMatch(targetingColorSpace: $1) } as @MainActor @Sendable (LowLevelRenderer, CoreGraphics.CGColorSpace) throws -> Void", { try $0.setColorMatch(targetingColorSpace: $1) } as @MainActor @Sendable (LowLevelRenderer, CoreGraphics.CGColorSpace) throws -> Void, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("RealityCoreRenderer.LowLevelRenderer.workingColorSpace(LowLevelRenderer)", "CoreGraphics.CGColorSpace", "{ $0.workingColorSpace } as @MainActor @Sendable (LowLevelRenderer) -> CoreGraphics.CGColorSpace", { $0.workingColorSpace } as @MainActor @Sendable (LowLevelRenderer) -> CoreGraphics.CGColorSpace, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
