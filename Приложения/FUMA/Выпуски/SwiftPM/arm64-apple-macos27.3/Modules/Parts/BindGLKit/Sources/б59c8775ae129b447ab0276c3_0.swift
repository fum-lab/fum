// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GLKit
import OpenGL

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б59c8775ae129b447ab0276c3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GLKit.GLKFogMode.init(rawValue:OpenGL.GLint)", "GLKFogMode?", "{ GLKFogMode(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKFogMode?", { GLKFogMode(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKFogMode?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKLightingType.init(rawValue:OpenGL.GLint)", "GLKLightingType?", "{ GLKLightingType(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKLightingType?", { GLKLightingType(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKLightingType?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKTextureEnvMode.init(rawValue:OpenGL.GLint)", "GLKTextureEnvMode?", "{ GLKTextureEnvMode(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureEnvMode?", { GLKTextureEnvMode(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureEnvMode?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKTextureInfoAlphaState.init(rawValue:OpenGL.GLint)", "GLKTextureInfoAlphaState?", "{ GLKTextureInfoAlphaState(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureInfoAlphaState?", { GLKTextureInfoAlphaState(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureInfoAlphaState?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKTextureInfoOrigin.init(rawValue:OpenGL.GLint)", "GLKTextureInfoOrigin?", "{ GLKTextureInfoOrigin(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureInfoOrigin?", { GLKTextureInfoOrigin(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureInfoOrigin?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKTextureLoaderError.Code.init(rawValue:OpenGL.GLuint)", "GLKTextureLoaderError.Code?", "{ GLKTextureLoaderError.Code(rawValue: $0) } as @Sendable (OpenGL.GLuint) -> GLKTextureLoaderError.Code?", { GLKTextureLoaderError.Code(rawValue: $0) } as @Sendable (OpenGL.GLuint) -> GLKTextureLoaderError.Code?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKTextureTarget.init(rawValue:OpenGL.GLenum)", "GLKTextureTarget?", "{ GLKTextureTarget(rawValue: $0) } as @Sendable (OpenGL.GLenum) -> GLKTextureTarget?", { GLKTextureTarget(rawValue: $0) } as @Sendable (OpenGL.GLenum) -> GLKTextureTarget?, зависимости: ["OpenGL"])
        добавить("GLKit.GLKVertexAttrib.init(rawValue:OpenGL.GLint)", "GLKVertexAttrib?", "{ GLKVertexAttrib(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKVertexAttrib?", { GLKVertexAttrib(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKVertexAttrib?, зависимости: ["OpenGL"])
    }
}
#endif
