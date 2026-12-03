// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcb2f75a8adbcab69f4961740_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNRenderer.nextFrameTime(SCNRenderer)", "CoreFoundation.CFTimeInterval", "{ $0.nextFrameTime } as @MainActor @Sendable (SCNRenderer) -> CoreFoundation.CFTimeInterval", { $0.nextFrameTime } as @MainActor @Sendable (SCNRenderer) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SceneKit.SCNRenderer.render(SCNRenderer,CoreFoundation.CFTimeInterval)", "Void", "{ $0.render(atTime: $1) } as @MainActor @Sendable (SCNRenderer, CoreFoundation.CFTimeInterval) -> Void", { $0.render(atTime: $1) } as @MainActor @Sendable (SCNRenderer, CoreFoundation.CFTimeInterval) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SceneKit.SCNRenderer.update(SCNRenderer,CoreFoundation.CFTimeInterval)", "Void", "{ $0.update(atTime: $1) } as @MainActor @Sendable (SCNRenderer, CoreFoundation.CFTimeInterval) -> Void", { $0.update(atTime: $1) } as @MainActor @Sendable (SCNRenderer, CoreFoundation.CFTimeInterval) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SceneKit.SCNRenderer.updateProbes(SCNRenderer,[SCNNode],CoreFoundation.CFTimeInterval)", "Void", "{ $0.updateProbes($1, atTime: $2) } as @MainActor @Sendable (SCNRenderer, [SCNNode], CoreFoundation.CFTimeInterval) -> Void", { $0.updateProbes($1, atTime: $2) } as @MainActor @Sendable (SCNRenderer, [SCNNode], CoreFoundation.CFTimeInterval) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SceneKit.SCNTransaction.animationDuration()", "CoreFoundation.CFTimeInterval", "{ SCNTransaction.animationDuration } as @Sendable () -> CoreFoundation.CFTimeInterval", { SCNTransaction.animationDuration } as @Sendable () -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"])
        добавить("SceneKit.SCNTransaction.animationDuration(CoreFoundation.CFTimeInterval) set", "Void", "{ SCNTransaction.animationDuration = $0 } as @Sendable (CoreFoundation.CFTimeInterval) -> Void", { SCNTransaction.animationDuration = $0 } as @Sendable (CoreFoundation.CFTimeInterval) -> Void, зависимости: ["CoreFoundation"])
    }
}
#endif
