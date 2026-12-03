// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б02937a4bc5ad083812a38cbf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.CAAnimation.fadeInDuration(QuartzCore.CAAnimation)", "CGFloat", "{ $0.fadeInDuration } as @MainActor @Sendable (QuartzCore.CAAnimation) -> CGFloat", { $0.fadeInDuration } as @MainActor @Sendable (QuartzCore.CAAnimation) -> CGFloat, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("SceneKit.CAAnimation.fadeInDuration(QuartzCore.CAAnimation,CGFloat) set", "Void", "{ $0.fadeInDuration = $1 } as @MainActor @Sendable (inout QuartzCore.CAAnimation, CGFloat) -> Void", { $0.fadeInDuration = $1 } as @MainActor @Sendable (inout QuartzCore.CAAnimation, CGFloat) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.CAAnimation.fadeOutDuration(QuartzCore.CAAnimation)", "CGFloat", "{ $0.fadeOutDuration } as @MainActor @Sendable (QuartzCore.CAAnimation) -> CGFloat", { $0.fadeOutDuration } as @MainActor @Sendable (QuartzCore.CAAnimation) -> CGFloat, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("SceneKit.CAAnimation.fadeOutDuration(QuartzCore.CAAnimation,CGFloat) set", "Void", "{ $0.fadeOutDuration = $1 } as @MainActor @Sendable (inout QuartzCore.CAAnimation, CGFloat) -> Void", { $0.fadeOutDuration = $1 } as @MainActor @Sendable (inout QuartzCore.CAAnimation, CGFloat) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.CAAnimation.usesSceneTimeBase(QuartzCore.CAAnimation)", "Bool", "{ $0.usesSceneTimeBase } as @MainActor @Sendable (QuartzCore.CAAnimation) -> Bool", { $0.usesSceneTimeBase } as @MainActor @Sendable (QuartzCore.CAAnimation) -> Bool, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("SceneKit.CAAnimation.usesSceneTimeBase(QuartzCore.CAAnimation,Bool) set", "Void", "{ $0.usesSceneTimeBase = $1 } as @MainActor @Sendable (inout QuartzCore.CAAnimation, Bool) -> Void", { $0.usesSceneTimeBase = $1 } as @MainActor @Sendable (inout QuartzCore.CAAnimation, Bool) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.SCNAnimation.init(caAnimation:QuartzCore.CAAnimation)", "SCNAnimation", "{ SCNAnimation(caAnimation: $0) } as @MainActor @Sendable (QuartzCore.CAAnimation) -> SCNAnimation", { SCNAnimation(caAnimation: $0) } as @MainActor @Sendable (QuartzCore.CAAnimation) -> SCNAnimation, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.SCNParticlePropertyController.animation(SCNParticlePropertyController)", "QuartzCore.CAAnimation", "{ $0.animation } as @MainActor @Sendable (SCNParticlePropertyController) -> QuartzCore.CAAnimation", { $0.animation } as @MainActor @Sendable (SCNParticlePropertyController) -> QuartzCore.CAAnimation, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNParticlePropertyController.animation(SCNParticlePropertyController,QuartzCore.CAAnimation) set", "Void", "{ $0.animation = $1 } as @MainActor @Sendable (inout SCNParticlePropertyController, QuartzCore.CAAnimation) -> Void", { $0.animation = $1 } as @MainActor @Sendable (inout SCNParticlePropertyController, QuartzCore.CAAnimation) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.SCNParticlePropertyController.init(animation:QuartzCore.CAAnimation)", "SCNParticlePropertyController", "{ SCNParticlePropertyController(animation: $0) } as @MainActor @Sendable (QuartzCore.CAAnimation) -> SCNParticlePropertyController", { SCNParticlePropertyController(animation: $0) } as @MainActor @Sendable (QuartzCore.CAAnimation) -> SCNParticlePropertyController, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.SCNTimingFunction.init(caMediaTimingFunction:QuartzCore.CAMediaTimingFunction)", "SCNTimingFunction", "{ SCNTimingFunction(caMediaTimingFunction: $0) } as @MainActor @Sendable (QuartzCore.CAMediaTimingFunction) -> SCNTimingFunction", { SCNTimingFunction(caMediaTimingFunction: $0) } as @MainActor @Sendable (QuartzCore.CAMediaTimingFunction) -> SCNTimingFunction, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.SCNTransaction.animationTimingFunction()", "QuartzCore.CAMediaTimingFunction?", "{ SCNTransaction.animationTimingFunction } as @MainActor @Sendable () -> QuartzCore.CAMediaTimingFunction?", { SCNTransaction.animationTimingFunction } as @MainActor @Sendable () -> QuartzCore.CAMediaTimingFunction?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("SceneKit.SCNTransaction.animationTimingFunction(QuartzCore.CAMediaTimingFunction?) set", "Void", "{ SCNTransaction.animationTimingFunction = $0 } as @MainActor @Sendable (QuartzCore.CAMediaTimingFunction?) -> Void", { SCNTransaction.animationTimingFunction = $0 } as @MainActor @Sendable (QuartzCore.CAMediaTimingFunction?) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
#endif
