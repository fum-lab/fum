// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import RealityKit

@MainActor func примерRealityFoundation(_ значения: inout [String: String]) {
    значения["RealityFoundation.AccessibilityComponent.SupportedActions.init(rawValue:Int)"] = String(AccessibilityComponent.SupportedActions.activate.rawValue as Int)
    значения["RealityFoundation.ActionEventType.init(rawValue:UInt)"] = String(ActionEventType.ended.rawValue as UInt)
    значения["RealityFoundation.AnchoringComponent.Target.Alignment.init(rawValue:UInt8)"] = String(AnchoringComponent.Target.Alignment.any.rawValue as UInt8)
    значения["RealityFoundation.AnchoringComponent.Target.Classification.init(rawValue:UInt64)"] = String(AnchoringComponent.Target.Classification.any.rawValue as UInt64)
    значения["RealityFoundation.AnimationFillMode.init(rawValue:Int8)"] = String(AnimationFillMode.backwards.rawValue as Int8)
    значения["RealityFoundation.AudioFileResource.LoadingStrategy.init(rawValue:String)"] = String(AudioFileResource.LoadingStrategy.preload.rawValue as String)
    значения["RealityFoundation.CharacterControllerComponent.CollisionFlags.init(rawValue:UInt8)"] = String(CharacterControllerComponent.CollisionFlags.bottom.rawValue as UInt8)
    значения["RealityFoundation.CollisionComponent.CollisionOptions.init(rawValue:UInt)"] = String(CollisionComponent.CollisionOptions.fullContactInformation.rawValue as UInt)
    значения["RealityFoundation.CollisionGroup.init(rawValue:UInt32)"] = String(CollisionGroup.all.rawValue as UInt32)
    значения["RealityFoundation.EmphasizeAction.EmphasisAnimationStyle.init(rawValue:Int)"] = String(EmphasizeAction.EmphasisAnimationStyle.basic.rawValue as Int)
    значения["RealityFoundation.EmphasizeAction.EmphasisMotionType.init(rawValue:Int)"] = String(EmphasizeAction.EmphasisMotionType.blink.rawValue as Int)
    значения["RealityFoundation.GaussianSplatEvents.RenderingChanged.Status.init(rawValue:Int)"] = String(GaussianSplatEvents.RenderingChanged.Status.low.rawValue as Int)
    значения["RealityFoundation.GaussianSplatResource.SphericalHarmonicDegree.init(rawValue:UInt8)"] = String(GaussianSplatResource.SphericalHarmonicDegree.first.rawValue as UInt8)
    значения["RealityFoundation.IKComponent.Constraint.DemandOptions.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in IKComponent.Constraint.DemandOptions(rawValue: n).rawValue }
    значения["RealityFoundation.InputTargetComponent.InputType.init(rawValue:UInt32)"] = String(InputTargetComponent.InputType.all.rawValue as UInt32)
    значения["RealityFoundation.ModelDebugOptionsComponent.VisualizationMode.init(rawValue:String)"] = String(ModelDebugOptionsComponent.VisualizationMode.ambientOcclusion.rawValue as String)
    значения["RealityFoundation.NavigationMeshResource.Area.init(rawValue:UInt8)"] = подобрать { (n: UInt8) -> UInt8? in NavigationMeshResource.Area(rawValue: n).rawValue }
    значения["RealityFoundation.NavigationMeshResource.Flag.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in NavigationMeshResource.Flag(rawValue: n).rawValue }
    значения["RealityFoundation.NavigationMeshResource.FlagGroup.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in NavigationMeshResource.FlagGroup(rawValue: n).rawValue }
    значения["RealityFoundation.NavigationMeshResource.Layer.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in NavigationMeshResource.Layer(rawValue: n).rawValue }
    значения["RealityFoundation.PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureDimension.init(rawValue:UInt)"] = String(PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureDimension.eightK.rawValue as UInt)
    значения["RealityFoundation.PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureMapOutputs.init(rawValue:UInt)"] = String(PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureMapOutputs.all.rawValue as UInt)
    значения["RealityFoundation.PhotogrammetrySession.Request.Detail.init(rawValue:Int)"] = String(PhotogrammetrySession.Request.Detail.custom.rawValue as Int)
    значения["RealityFoundation.PhysicsBodyParameterTypes.init(rawValue:UInt32)"] = String(PhysicsBodyParameterTypes.angularVelocity.rawValue as UInt32)
    значения["RealityFoundation.PhysicsSimulationComponent.CollisionOptions.init(rawValue:UInt8)"] = String(PhysicsSimulationComponent.CollisionOptions.all.rawValue as UInt8)
    значения["RealityFoundation.PortalComponent.Options.init(rawValue:UInt)"] = String(PortalComponent.Options.allowCrossing.rawValue as UInt)
    значения["RealityFoundation.SpotLightComponent.Shadow.QualityMode.init(rawValue:Int)"] = String(SpotLightComponent.Shadow.QualityMode.high.rawValue as Int)
    значения["RealityFoundation.VideoPlayerEvents.ContentTypeDidChange.ContentType.init(rawValue:UInt8)"] = String(VideoPlayerEvents.ContentTypeDidChange.ContentType.invalid.rawValue as UInt8)
}
