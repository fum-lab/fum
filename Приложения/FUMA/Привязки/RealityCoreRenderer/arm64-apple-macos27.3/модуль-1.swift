// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityCoreRenderer.LowLevelRenderer.ColorMatch.init(workingColorSpace:CoreGraphics.CGColorSpace,targetColorSpace:CoreGraphics.CGColorSpace) throws", "LowLevelRenderer.ColorMatch", "{ try LowLevelRenderer.ColorMatch(workingColorSpace: $0, targetColorSpace: $1) } as @MainActor @Sendable (CoreGraphics.CGColorSpace, CoreGraphics.CGColorSpace) throws -> LowLevelRenderer.ColorMatch", { try LowLevelRenderer.ColorMatch(workingColorSpace: $0, targetColorSpace: $1) } as @MainActor @Sendable (CoreGraphics.CGColorSpace, CoreGraphics.CGColorSpace) throws -> LowLevelRenderer.ColorMatch, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("RealityCoreRenderer.LowLevelRenderer.setColorMatch(LowLevelRenderer,CoreGraphics.CGColorSpace) throws", "Void", "{ try $0.setColorMatch(targetingColorSpace: $1) } as @MainActor @Sendable (LowLevelRenderer, CoreGraphics.CGColorSpace) throws -> Void", { try $0.setColorMatch(targetingColorSpace: $1) } as @MainActor @Sendable (LowLevelRenderer, CoreGraphics.CGColorSpace) throws -> Void, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("RealityCoreRenderer.LowLevelRenderer.workingColorSpace(LowLevelRenderer)", "CoreGraphics.CGColorSpace", "{ $0.workingColorSpace } as @MainActor @Sendable (LowLevelRenderer) -> CoreGraphics.CGColorSpace", { $0.workingColorSpace } as @MainActor @Sendable (LowLevelRenderer) -> CoreGraphics.CGColorSpace, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
