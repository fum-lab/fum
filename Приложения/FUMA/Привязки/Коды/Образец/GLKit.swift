// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import GLKit
import OpenGL

@MainActor func примерGLKit(_ числа: inout [String: String]) {
    let _: UInt32.Type = OpenGL.GLenum.self
    let _: Int32.Type = OpenGL.GLint.self
    let _: UInt32.Type = OpenGL.GLuint.self
    числа["GLKit.GLKFogMode.init(rawValue:OpenGL.GLint)"] = String(GLKFogMode.exp.rawValue as Int32)
    числа["GLKit.GLKLightingType.init(rawValue:OpenGL.GLint)"] = String(GLKLightingType.perPixel.rawValue as Int32)
    числа["GLKit.GLKTextureEnvMode.init(rawValue:OpenGL.GLint)"] = String(GLKTextureEnvMode.decal.rawValue as Int32)
    числа["GLKit.GLKTextureInfoAlphaState.init(rawValue:OpenGL.GLint)"] = String(GLKTextureInfoAlphaState.nonPremultiplied.rawValue as Int32)
    числа["GLKit.GLKTextureInfoOrigin.init(rawValue:OpenGL.GLint)"] = String(GLKTextureInfoOrigin.bottomLeft.rawValue as Int32)
    числа["GLKit.GLKTextureLoaderError.Code.init(rawValue:OpenGL.GLuint)"] = String(GLKTextureLoaderError.Code.alphaPremultiplicationFailure.rawValue as UInt32)
    числа["GLKit.GLKTextureTarget.init(rawValue:OpenGL.GLenum)"] = String(GLKTextureTarget.target2D.rawValue as UInt32)
    числа["GLKit.GLKVertexAttrib.init(rawValue:OpenGL.GLint)"] = String(GLKVertexAttrib.color.rawValue as Int32)
}
