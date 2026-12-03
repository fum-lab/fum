// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OpenGL

@MainActor func примерOpenGL(_ числа: inout [String: String]) {
    числа["OpenGL.CGLCPContextPriorityRequest.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLCPContextPriorityRequest(rawValue: n).rawValue }
    числа["OpenGL.CGLContextEnable.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLContextEnable(rawValue: n).rawValue }
    числа["OpenGL.CGLContextParameter.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLContextParameter(rawValue: n).rawValue }
    числа["OpenGL.CGLError.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLError(rawValue: n).rawValue }
    числа["OpenGL.CGLGPURestartStatus.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLGPURestartStatus(rawValue: n).rawValue }
    числа["OpenGL.CGLGlobalOption.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLGlobalOption(rawValue: n).rawValue }
    числа["OpenGL.CGLOpenGLProfile.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLOpenGLProfile(rawValue: n).rawValue }
    числа["OpenGL.CGLPixelFormatAttribute.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLPixelFormatAttribute(rawValue: n).rawValue }
    числа["OpenGL.CGLRendererProperty.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CGLRendererProperty(rawValue: n).rawValue }
}
