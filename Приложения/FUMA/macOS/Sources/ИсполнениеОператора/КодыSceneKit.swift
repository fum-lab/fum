// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SceneKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSceneKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SceneKit.SCNActionTimingMode.rawValue(SCNActionTimingMode)", "Int", "{ $0.rawValue } as @Sendable (SCNActionTimingMode) -> Int", { $0.rawValue } as @Sendable (SCNActionTimingMode) -> Int)
        добавить("SceneKit.SCNAntialiasingMode.rawValue(SCNAntialiasingMode)", "UInt", "{ $0.rawValue } as @Sendable (SCNAntialiasingMode) -> UInt", { $0.rawValue } as @Sendable (SCNAntialiasingMode) -> UInt)
        добавить("SceneKit.SCNBillboardAxis.rawValue(SCNBillboardAxis)", "UInt", "{ $0.rawValue } as @Sendable (SCNBillboardAxis) -> UInt", { $0.rawValue } as @Sendable (SCNBillboardAxis) -> UInt)
        добавить("SceneKit.SCNBlendMode.rawValue(SCNBlendMode)", "Int", "{ $0.rawValue } as @Sendable (SCNBlendMode) -> Int", { $0.rawValue } as @Sendable (SCNBlendMode) -> Int)
        добавить("SceneKit.SCNBufferFrequency.rawValue(SCNBufferFrequency)", "Int", "{ $0.rawValue } as @Sendable (SCNBufferFrequency) -> Int", { $0.rawValue } as @Sendable (SCNBufferFrequency) -> Int)
        добавить("SceneKit.SCNCameraProjectionDirection.rawValue(SCNCameraProjectionDirection)", "Int", "{ $0.rawValue } as @Sendable (SCNCameraProjectionDirection) -> Int", { $0.rawValue } as @Sendable (SCNCameraProjectionDirection) -> Int)
        добавить("SceneKit.SCNChamferMode.rawValue(SCNChamferMode)", "Int", "{ $0.rawValue } as @Sendable (SCNChamferMode) -> Int", { $0.rawValue } as @Sendable (SCNChamferMode) -> Int)
        добавить("SceneKit.SCNColorMask.rawValue(SCNColorMask)", "Int", "{ $0.rawValue } as @Sendable (SCNColorMask) -> Int", { $0.rawValue } as @Sendable (SCNColorMask) -> Int)
        добавить("SceneKit.SCNCullMode.rawValue(SCNCullMode)", "Int", "{ $0.rawValue } as @Sendable (SCNCullMode) -> Int", { $0.rawValue } as @Sendable (SCNCullMode) -> Int)
        добавить("SceneKit.SCNDebugOptions.rawValue(SCNDebugOptions)", "UInt", "{ $0.rawValue } as @Sendable (SCNDebugOptions) -> UInt", { $0.rawValue } as @Sendable (SCNDebugOptions) -> UInt)
        добавить("SceneKit.SCNFillMode.rawValue(SCNFillMode)", "UInt", "{ $0.rawValue } as @Sendable (SCNFillMode) -> UInt", { $0.rawValue } as @Sendable (SCNFillMode) -> UInt)
        добавить("SceneKit.SCNFilterMode.rawValue(SCNFilterMode)", "Int", "{ $0.rawValue } as @Sendable (SCNFilterMode) -> Int", { $0.rawValue } as @Sendable (SCNFilterMode) -> Int)
        добавить("SceneKit.SCNGeometryPrimitiveType.rawValue(SCNGeometryPrimitiveType)", "Int", "{ $0.rawValue } as @Sendable (SCNGeometryPrimitiveType) -> Int", { $0.rawValue } as @Sendable (SCNGeometryPrimitiveType) -> Int)
        добавить("SceneKit.SCNHitTestSearchMode.rawValue(SCNHitTestSearchMode)", "Int", "{ $0.rawValue } as @Sendable (SCNHitTestSearchMode) -> Int", { $0.rawValue } as @Sendable (SCNHitTestSearchMode) -> Int)
        добавить("SceneKit.SCNInteractionMode.rawValue(SCNInteractionMode)", "Int", "{ $0.rawValue } as @Sendable (SCNInteractionMode) -> Int", { $0.rawValue } as @Sendable (SCNInteractionMode) -> Int)
        добавить("SceneKit.SCNLightAreaType.rawValue(SCNLightAreaType)", "Int", "{ $0.rawValue } as @Sendable (SCNLightAreaType) -> Int", { $0.rawValue } as @Sendable (SCNLightAreaType) -> Int)
        добавить("SceneKit.SCNLightProbeType.rawValue(SCNLightProbeType)", "Int", "{ $0.rawValue } as @Sendable (SCNLightProbeType) -> Int", { $0.rawValue } as @Sendable (SCNLightProbeType) -> Int)
        добавить("SceneKit.SCNLightProbeUpdateType.rawValue(SCNLightProbeUpdateType)", "Int", "{ $0.rawValue } as @Sendable (SCNLightProbeUpdateType) -> Int", { $0.rawValue } as @Sendable (SCNLightProbeUpdateType) -> Int)
        добавить("SceneKit.SCNMorpherCalculationMode.rawValue(SCNMorpherCalculationMode)", "Int", "{ $0.rawValue } as @Sendable (SCNMorpherCalculationMode) -> Int", { $0.rawValue } as @Sendable (SCNMorpherCalculationMode) -> Int)
        добавить("SceneKit.SCNMovabilityHint.rawValue(SCNMovabilityHint)", "Int", "{ $0.rawValue } as @Sendable (SCNMovabilityHint) -> Int", { $0.rawValue } as @Sendable (SCNMovabilityHint) -> Int)
        добавить("SceneKit.SCNNodeFocusBehavior.rawValue(SCNNodeFocusBehavior)", "Int", "{ $0.rawValue } as @Sendable (SCNNodeFocusBehavior) -> Int", { $0.rawValue } as @Sendable (SCNNodeFocusBehavior) -> Int)
        добавить("SceneKit.SCNParticleBirthDirection.rawValue(SCNParticleBirthDirection)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleBirthDirection) -> Int", { $0.rawValue } as @Sendable (SCNParticleBirthDirection) -> Int)
        добавить("SceneKit.SCNParticleBirthLocation.rawValue(SCNParticleBirthLocation)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleBirthLocation) -> Int", { $0.rawValue } as @Sendable (SCNParticleBirthLocation) -> Int)
        добавить("SceneKit.SCNParticleBlendMode.rawValue(SCNParticleBlendMode)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleBlendMode) -> Int", { $0.rawValue } as @Sendable (SCNParticleBlendMode) -> Int)
        добавить("SceneKit.SCNParticleEvent.rawValue(SCNParticleEvent)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleEvent) -> Int", { $0.rawValue } as @Sendable (SCNParticleEvent) -> Int)
        добавить("SceneKit.SCNParticleImageSequenceAnimationMode.rawValue(SCNParticleImageSequenceAnimationMode)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleImageSequenceAnimationMode) -> Int", { $0.rawValue } as @Sendable (SCNParticleImageSequenceAnimationMode) -> Int)
        добавить("SceneKit.SCNParticleInputMode.rawValue(SCNParticleInputMode)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleInputMode) -> Int", { $0.rawValue } as @Sendable (SCNParticleInputMode) -> Int)
        добавить("SceneKit.SCNParticleModifierStage.rawValue(SCNParticleModifierStage)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleModifierStage) -> Int", { $0.rawValue } as @Sendable (SCNParticleModifierStage) -> Int)
        добавить("SceneKit.SCNParticleOrientationMode.rawValue(SCNParticleOrientationMode)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleOrientationMode) -> Int", { $0.rawValue } as @Sendable (SCNParticleOrientationMode) -> Int)
        добавить("SceneKit.SCNParticleSortingMode.rawValue(SCNParticleSortingMode)", "Int", "{ $0.rawValue } as @Sendable (SCNParticleSortingMode) -> Int", { $0.rawValue } as @Sendable (SCNParticleSortingMode) -> Int)
        добавить("SceneKit.SCNPhysicsBodyType.rawValue(SCNPhysicsBodyType)", "Int", "{ $0.rawValue } as @Sendable (SCNPhysicsBodyType) -> Int", { $0.rawValue } as @Sendable (SCNPhysicsBodyType) -> Int)
        добавить("SceneKit.SCNPhysicsCollisionCategory.rawValue(SCNPhysicsCollisionCategory)", "UInt", "{ $0.rawValue } as @Sendable (SCNPhysicsCollisionCategory) -> UInt", { $0.rawValue } as @Sendable (SCNPhysicsCollisionCategory) -> UInt)
        добавить("SceneKit.SCNPhysicsFieldScope.rawValue(SCNPhysicsFieldScope)", "Int", "{ $0.rawValue } as @Sendable (SCNPhysicsFieldScope) -> Int", { $0.rawValue } as @Sendable (SCNPhysicsFieldScope) -> Int)
        добавить("SceneKit.SCNReferenceLoadingPolicy.rawValue(SCNReferenceLoadingPolicy)", "Int", "{ $0.rawValue } as @Sendable (SCNReferenceLoadingPolicy) -> Int", { $0.rawValue } as @Sendable (SCNReferenceLoadingPolicy) -> Int)
        добавить("SceneKit.SCNRenderingAPI.rawValue(SCNRenderingAPI)", "UInt", "{ $0.rawValue } as @Sendable (SCNRenderingAPI) -> UInt", { $0.rawValue } as @Sendable (SCNRenderingAPI) -> UInt)
        добавить("SceneKit.SCNSceneSourceStatus.rawValue(SCNSceneSourceStatus)", "Int", "{ $0.rawValue } as @Sendable (SCNSceneSourceStatus) -> Int", { $0.rawValue } as @Sendable (SCNSceneSourceStatus) -> Int)
        добавить("SceneKit.SCNShadowMode.rawValue(SCNShadowMode)", "Int", "{ $0.rawValue } as @Sendable (SCNShadowMode) -> Int", { $0.rawValue } as @Sendable (SCNShadowMode) -> Int)
        добавить("SceneKit.SCNTessellationSmoothingMode.rawValue(SCNTessellationSmoothingMode)", "Int", "{ $0.rawValue } as @Sendable (SCNTessellationSmoothingMode) -> Int", { $0.rawValue } as @Sendable (SCNTessellationSmoothingMode) -> Int)
        добавить("SceneKit.SCNTransparencyMode.rawValue(SCNTransparencyMode)", "Int", "{ $0.rawValue } as @Sendable (SCNTransparencyMode) -> Int", { $0.rawValue } as @Sendable (SCNTransparencyMode) -> Int)
        добавить("SceneKit.SCNWrapMode.rawValue(SCNWrapMode)", "Int", "{ $0.rawValue } as @Sendable (SCNWrapMode) -> Int", { $0.rawValue } as @Sendable (SCNWrapMode) -> Int)
    }
}
#endif
