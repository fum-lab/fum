// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import QuartzCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfb87f48886f8b9b475aa0c88_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuartzCore.CACurrentMediaTime()", "CoreFoundation.CFTimeInterval", "QuartzCore.CACurrentMediaTime as @Sendable () -> CoreFoundation.CFTimeInterval", QuartzCore.CACurrentMediaTime as @Sendable () -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"])
        добавить("QuartzCore.CADisplayLink.duration(CADisplayLink)", "CoreFoundation.CFTimeInterval", "{ $0.duration } as @MainActor @Sendable (CADisplayLink) -> CoreFoundation.CFTimeInterval", { $0.duration } as @MainActor @Sendable (CADisplayLink) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CADisplayLink.targetTimestamp(CADisplayLink)", "CoreFoundation.CFTimeInterval", "{ $0.targetTimestamp } as @MainActor @Sendable (CADisplayLink) -> CoreFoundation.CFTimeInterval", { $0.targetTimestamp } as @MainActor @Sendable (CADisplayLink) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CADisplayLink.timestamp(CADisplayLink)", "CoreFoundation.CFTimeInterval", "{ $0.timestamp } as @MainActor @Sendable (CADisplayLink) -> CoreFoundation.CFTimeInterval", { $0.timestamp } as @MainActor @Sendable (CADisplayLink) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CALayer.convertTime(CALayer,CoreFoundation.CFTimeInterval,from:CALayer?)", "CoreFoundation.CFTimeInterval", "{ $0.convertTime($1, from: $2) } as @MainActor @Sendable (CALayer, CoreFoundation.CFTimeInterval, CALayer?) -> CoreFoundation.CFTimeInterval", { $0.convertTime($1, from: $2) } as @MainActor @Sendable (CALayer, CoreFoundation.CFTimeInterval, CALayer?) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CALayer.convertTime(CALayer,CoreFoundation.CFTimeInterval,to:CALayer?)", "CoreFoundation.CFTimeInterval", "{ $0.convertTime($1, to: $2) } as @MainActor @Sendable (CALayer, CoreFoundation.CFTimeInterval, CALayer?) -> CoreFoundation.CFTimeInterval", { $0.convertTime($1, to: $2) } as @MainActor @Sendable (CALayer, CoreFoundation.CFTimeInterval, CALayer?) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CAMetalDisplayLink.Update.targetPresentationTimestamp(CAMetalDisplayLink.Update)", "CoreFoundation.CFTimeInterval", "{ $0.targetPresentationTimestamp } as @MainActor @Sendable (CAMetalDisplayLink.Update) -> CoreFoundation.CFTimeInterval", { $0.targetPresentationTimestamp } as @MainActor @Sendable (CAMetalDisplayLink.Update) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CAMetalDisplayLink.Update.targetTimestamp(CAMetalDisplayLink.Update)", "CoreFoundation.CFTimeInterval", "{ $0.targetTimestamp } as @MainActor @Sendable (CAMetalDisplayLink.Update) -> CoreFoundation.CFTimeInterval", { $0.targetTimestamp } as @MainActor @Sendable (CAMetalDisplayLink.Update) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CARenderer.nextFrameTime(CARenderer)", "CoreFoundation.CFTimeInterval", "{ $0.nextFrameTime() } as @MainActor @Sendable (CARenderer) -> CoreFoundation.CFTimeInterval", { $0.nextFrameTime() } as @MainActor @Sendable (CARenderer) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CAReplicatorLayer.instanceDelay(CAReplicatorLayer)", "CoreFoundation.CFTimeInterval", "{ $0.instanceDelay } as @MainActor @Sendable (CAReplicatorLayer) -> CoreFoundation.CFTimeInterval", { $0.instanceDelay } as @MainActor @Sendable (CAReplicatorLayer) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавитьИзменение("QuartzCore.CAReplicatorLayer.instanceDelay(CAReplicatorLayer,CoreFoundation.CFTimeInterval) set", "Void", "{ $0.instanceDelay = $1 } as @MainActor @Sendable (inout CAReplicatorLayer, CoreFoundation.CFTimeInterval) -> Void", { $0.instanceDelay = $1 } as @MainActor @Sendable (inout CAReplicatorLayer, CoreFoundation.CFTimeInterval) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CASpringAnimation.init(perceptualDuration:CoreFoundation.CFTimeInterval,bounce:CGFloat)", "CASpringAnimation", "{ CASpringAnimation(perceptualDuration: $0, bounce: $1) } as @MainActor @Sendable (CoreFoundation.CFTimeInterval, CGFloat) -> CASpringAnimation", { CASpringAnimation(perceptualDuration: $0, bounce: $1) } as @MainActor @Sendable (CoreFoundation.CFTimeInterval, CGFloat) -> CASpringAnimation, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CASpringAnimation.perceptualDuration(CASpringAnimation)", "CoreFoundation.CFTimeInterval", "{ $0.perceptualDuration } as @MainActor @Sendable (CASpringAnimation) -> CoreFoundation.CFTimeInterval", { $0.perceptualDuration } as @MainActor @Sendable (CASpringAnimation) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CASpringAnimation.settlingDuration(CASpringAnimation)", "CoreFoundation.CFTimeInterval", "{ $0.settlingDuration } as @MainActor @Sendable (CASpringAnimation) -> CoreFoundation.CFTimeInterval", { $0.settlingDuration } as @MainActor @Sendable (CASpringAnimation) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuartzCore.CATiledLayer.fadeDuration()", "CoreFoundation.CFTimeInterval", "{ CATiledLayer.fadeDuration() } as @Sendable () -> CoreFoundation.CFTimeInterval", { CATiledLayer.fadeDuration() } as @Sendable () -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"])
        добавить("QuartzCore.CATransaction.animationDuration()", "CoreFoundation.CFTimeInterval", "{ CATransaction.animationDuration() } as @Sendable () -> CoreFoundation.CFTimeInterval", { CATransaction.animationDuration() } as @Sendable () -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"])
        добавить("QuartzCore.CATransaction.setAnimationDuration(CoreFoundation.CFTimeInterval)", "Void", "{ CATransaction.setAnimationDuration($0) } as @Sendable (CoreFoundation.CFTimeInterval) -> Void", { CATransaction.setAnimationDuration($0) } as @Sendable (CoreFoundation.CFTimeInterval) -> Void, зависимости: ["CoreFoundation"])
    }
}
#endif
