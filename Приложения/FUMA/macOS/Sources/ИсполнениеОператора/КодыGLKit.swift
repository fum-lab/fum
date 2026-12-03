// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import GLKit
import OpenGL

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыGLKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("GLKit.GLKFogMode.rawValue(GLKFogMode)", "Int32", "{ $0.rawValue } as @Sendable (GLKFogMode) -> Int32", { $0.rawValue } as @Sendable (GLKFogMode) -> Int32)
        добавить("GLKit.GLKLightingType.rawValue(GLKLightingType)", "Int32", "{ $0.rawValue } as @Sendable (GLKLightingType) -> Int32", { $0.rawValue } as @Sendable (GLKLightingType) -> Int32)
        добавить("GLKit.GLKTextureEnvMode.rawValue(GLKTextureEnvMode)", "Int32", "{ $0.rawValue } as @Sendable (GLKTextureEnvMode) -> Int32", { $0.rawValue } as @Sendable (GLKTextureEnvMode) -> Int32)
        добавить("GLKit.GLKTextureInfoAlphaState.rawValue(GLKTextureInfoAlphaState)", "Int32", "{ $0.rawValue } as @Sendable (GLKTextureInfoAlphaState) -> Int32", { $0.rawValue } as @Sendable (GLKTextureInfoAlphaState) -> Int32)
        добавить("GLKit.GLKTextureInfoOrigin.rawValue(GLKTextureInfoOrigin)", "Int32", "{ $0.rawValue } as @Sendable (GLKTextureInfoOrigin) -> Int32", { $0.rawValue } as @Sendable (GLKTextureInfoOrigin) -> Int32)
        добавить("GLKit.GLKTextureLoaderError.Code.rawValue(GLKTextureLoaderError.Code)", "UInt32", "{ $0.rawValue } as @Sendable (GLKTextureLoaderError.Code) -> UInt32", { $0.rawValue } as @Sendable (GLKTextureLoaderError.Code) -> UInt32)
        добавить("GLKit.GLKTextureTarget.rawValue(GLKTextureTarget)", "UInt32", "{ $0.rawValue } as @Sendable (GLKTextureTarget) -> UInt32", { $0.rawValue } as @Sendable (GLKTextureTarget) -> UInt32)
        добавить("GLKit.GLKVertexAttrib.rawValue(GLKVertexAttrib)", "Int32", "{ $0.rawValue } as @Sendable (GLKVertexAttrib) -> Int32", { $0.rawValue } as @Sendable (GLKVertexAttrib) -> Int32)
    }
}
#endif
