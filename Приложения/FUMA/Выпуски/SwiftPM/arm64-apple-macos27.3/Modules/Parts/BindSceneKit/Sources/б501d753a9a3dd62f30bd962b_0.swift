// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б501d753a9a3dd62f30bd962b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNAction.repeat(SCNAction,count:Int)", "SCNAction", "{ SCNAction.`repeat`($0, count: $1) } as @MainActor @Sendable (SCNAction, Int) -> SCNAction", { SCNAction.`repeat`($0, count: $1) } as @MainActor @Sendable (SCNAction, Int) -> SCNAction, главныйАктор: true)
        добавить("SceneKit.SCNAntialiasingMode.multisampling16X()", "SCNAntialiasingMode", "{ SCNAntialiasingMode.multisampling16X } as @Sendable () -> SCNAntialiasingMode", { SCNAntialiasingMode.multisampling16X } as @Sendable () -> SCNAntialiasingMode)
        добавить("SceneKit.SCNAntialiasingMode.multisampling8X()", "SCNAntialiasingMode", "{ SCNAntialiasingMode.multisampling8X } as @Sendable () -> SCNAntialiasingMode", { SCNAntialiasingMode.multisampling8X } as @Sendable () -> SCNAntialiasingMode)
        добавить("SceneKit.SCNPhysicsBody.static()", "SCNPhysicsBody", "{ SCNPhysicsBody.`static`() } as @MainActor @Sendable () -> SCNPhysicsBody", { SCNPhysicsBody.`static`() } as @MainActor @Sendable () -> SCNPhysicsBody, главныйАктор: true)
        добавить("SceneKit.SCNProgram.geometryShader(SCNProgram)", "String?", "{ $0.geometryShader } as @MainActor @Sendable (SCNProgram) -> String?", { $0.geometryShader } as @MainActor @Sendable (SCNProgram) -> String?, главныйАктор: true)
        добавитьИзменение("SceneKit.SCNProgram.geometryShader(SCNProgram,String?) set", "Void", "{ $0.geometryShader = $1 } as @MainActor @Sendable (inout SCNProgram, String?) -> Void", { $0.geometryShader = $1 } as @MainActor @Sendable (inout SCNProgram, String?) -> Void, главныйАктор: true)
        добавить("SceneKit.SCNProgram.tessellationControlShader(SCNProgram)", "String?", "{ $0.tessellationControlShader } as @MainActor @Sendable (SCNProgram) -> String?", { $0.tessellationControlShader } as @MainActor @Sendable (SCNProgram) -> String?, главныйАктор: true)
        добавитьИзменение("SceneKit.SCNProgram.tessellationControlShader(SCNProgram,String?) set", "Void", "{ $0.tessellationControlShader = $1 } as @MainActor @Sendable (inout SCNProgram, String?) -> Void", { $0.tessellationControlShader = $1 } as @MainActor @Sendable (inout SCNProgram, String?) -> Void, главныйАктор: true)
        добавить("SceneKit.SCNProgram.tessellationEvaluationShader(SCNProgram)", "String?", "{ $0.tessellationEvaluationShader } as @MainActor @Sendable (SCNProgram) -> String?", { $0.tessellationEvaluationShader } as @MainActor @Sendable (SCNProgram) -> String?, главныйАктор: true)
        добавитьИзменение("SceneKit.SCNProgram.tessellationEvaluationShader(SCNProgram,String?) set", "Void", "{ $0.tessellationEvaluationShader = $1 } as @MainActor @Sendable (inout SCNProgram, String?) -> Void", { $0.tessellationEvaluationShader = $1 } as @MainActor @Sendable (inout SCNProgram, String?) -> Void, главныйАктор: true)
        добавить("SceneKit.SCNRenderingAPI.openGLCore32()", "SCNRenderingAPI", "{ SCNRenderingAPI.openGLCore32 } as @Sendable () -> SCNRenderingAPI", { SCNRenderingAPI.openGLCore32 } as @Sendable () -> SCNRenderingAPI)
        добавить("SceneKit.SCNRenderingAPI.openGLCore41()", "SCNRenderingAPI", "{ SCNRenderingAPI.openGLCore41 } as @Sendable () -> SCNRenderingAPI", { SCNRenderingAPI.openGLCore41 } as @Sendable () -> SCNRenderingAPI)
        добавить("SceneKit.SCNRenderingAPI.openGLLegacy()", "SCNRenderingAPI", "{ SCNRenderingAPI.openGLLegacy } as @Sendable () -> SCNRenderingAPI", { SCNRenderingAPI.openGLLegacy } as @Sendable () -> SCNRenderingAPI)
        добавить("SceneKit.SCNText.textSize(SCNText)", "CGSize", "{ $0.textSize } as @MainActor @Sendable (SCNText) -> CGSize", { $0.textSize } as @MainActor @Sendable (SCNText) -> CGSize, главныйАктор: true)
        добавить("SceneKit.SCNVector3.init(x:CGFloat,y:CGFloat,z:CGFloat)", "SCNVector3", "{ SCNVector3(x: $0, y: $1, z: $2) } as @Sendable (CGFloat, CGFloat, CGFloat) -> SCNVector3", { SCNVector3(x: $0, y: $1, z: $2) } as @Sendable (CGFloat, CGFloat, CGFloat) -> SCNVector3)
        добавить("SceneKit.SCNVector3.x(SCNVector3)", "CGFloat", "{ $0.x } as @Sendable (SCNVector3) -> CGFloat", { $0.x } as @Sendable (SCNVector3) -> CGFloat)
        добавить("SceneKit.SCNVector3.y(SCNVector3)", "CGFloat", "{ $0.y } as @Sendable (SCNVector3) -> CGFloat", { $0.y } as @Sendable (SCNVector3) -> CGFloat)
        добавить("SceneKit.SCNVector3.z(SCNVector3)", "CGFloat", "{ $0.z } as @Sendable (SCNVector3) -> CGFloat", { $0.z } as @Sendable (SCNVector3) -> CGFloat)
        добавить("SceneKit.SCNVector3Make(CGFloat,CGFloat,CGFloat)", "SCNVector3", "SceneKit.SCNVector3Make as @Sendable (CGFloat, CGFloat, CGFloat) -> SCNVector3", SceneKit.SCNVector3Make as @Sendable (CGFloat, CGFloat, CGFloat) -> SCNVector3)
        добавить("SceneKit.SCNVector4.init(x:CGFloat,y:CGFloat,z:CGFloat,w:CGFloat)", "SCNVector4", "{ SCNVector4(x: $0, y: $1, z: $2, w: $3) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> SCNVector4", { SCNVector4(x: $0, y: $1, z: $2, w: $3) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> SCNVector4)
        добавить("SceneKit.SCNVector4.w(SCNVector4)", "CGFloat", "{ $0.w } as @Sendable (SCNVector4) -> CGFloat", { $0.w } as @Sendable (SCNVector4) -> CGFloat)
        добавить("SceneKit.SCNVector4.x(SCNVector4)", "CGFloat", "{ $0.x } as @Sendable (SCNVector4) -> CGFloat", { $0.x } as @Sendable (SCNVector4) -> CGFloat)
        добавить("SceneKit.SCNVector4.y(SCNVector4)", "CGFloat", "{ $0.y } as @Sendable (SCNVector4) -> CGFloat", { $0.y } as @Sendable (SCNVector4) -> CGFloat)
        добавить("SceneKit.SCNVector4.z(SCNVector4)", "CGFloat", "{ $0.z } as @Sendable (SCNVector4) -> CGFloat", { $0.z } as @Sendable (SCNVector4) -> CGFloat)
        добавить("SceneKit.SCNVector4Make(CGFloat,CGFloat,CGFloat,CGFloat)", "SCNVector4", "SceneKit.SCNVector4Make as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> SCNVector4", SceneKit.SCNVector4Make as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> SCNVector4)
        добавить("SceneKit.SCNView.drawableResizesAsynchronously(SCNView)", "Bool", "{ $0.drawableResizesAsynchronously } as @MainActor @Sendable (SCNView) -> Bool", { $0.drawableResizesAsynchronously } as @MainActor @Sendable (SCNView) -> Bool, главныйАктор: true)
        добавитьИзменение("SceneKit.SCNView.drawableResizesAsynchronously(SCNView,Bool) set", "Void", "{ $0.drawableResizesAsynchronously = $1 } as @MainActor @Sendable (inout SCNView, Bool) -> Void", { $0.drawableResizesAsynchronously = $1 } as @MainActor @Sendable (inout SCNView, Bool) -> Void, главныйАктор: true)
    }
}
#endif
