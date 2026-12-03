// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OpenGL

@MainActor func примерOpenGL(_ значения: inout [String: String]) {
    значения["OpenGL.CGLCPContextPriorityRequest.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLCPContextPriorityRequest(rawValue: n).rawValue }
    значения["OpenGL.CGLContextEnable.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLContextEnable(rawValue: n).rawValue }
    значения["OpenGL.CGLContextParameter.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLContextParameter(rawValue: n).rawValue }
    значения["OpenGL.CGLError.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLError(rawValue: n).rawValue }
    значения["OpenGL.CGLGPURestartStatus.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLGPURestartStatus(rawValue: n).rawValue }
    значения["OpenGL.CGLGlobalOption.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLGlobalOption(rawValue: n).rawValue }
    значения["OpenGL.CGLOpenGLProfile.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLOpenGLProfile(rawValue: n).rawValue }
    значения["OpenGL.CGLPixelFormatAttribute.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLPixelFormatAttribute(rawValue: n).rawValue }
    значения["OpenGL.CGLRendererProperty.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLRendererProperty(rawValue: n).rawValue }
}
