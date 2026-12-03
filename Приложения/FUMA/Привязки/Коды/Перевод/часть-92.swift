// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import GLKit
import OpenGL
@MainActor func часть9423(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKFogMode.init(rawValue:OpenGL.GLint)", { GLKFogMode(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKFogMode?)
    } else {
        try обработать("GLKit.GLKFogMode.init(rawValue:OpenGL.GLint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9429(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKLightingType.init(rawValue:OpenGL.GLint)", { GLKLightingType(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKLightingType?)
    } else {
        try обработать("GLKit.GLKLightingType.init(rawValue:OpenGL.GLint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9435(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKTextureEnvMode.init(rawValue:OpenGL.GLint)", { GLKTextureEnvMode(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureEnvMode?)
    } else {
        try обработать("GLKit.GLKTextureEnvMode.init(rawValue:OpenGL.GLint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9441(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKTextureInfoAlphaState.init(rawValue:OpenGL.GLint)", { GLKTextureInfoAlphaState(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureInfoAlphaState?)
    } else {
        try обработать("GLKit.GLKTextureInfoAlphaState.init(rawValue:OpenGL.GLint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9447(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKTextureInfoOrigin.init(rawValue:OpenGL.GLint)", { GLKTextureInfoOrigin(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKTextureInfoOrigin?)
    } else {
        try обработать("GLKit.GLKTextureInfoOrigin.init(rawValue:OpenGL.GLint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9453(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKTextureLoaderError.Code.init(rawValue:OpenGL.GLuint)", { GLKTextureLoaderError.Code(rawValue: $0) } as @Sendable (OpenGL.GLuint) -> GLKTextureLoaderError.Code?)
    } else {
        try обработать("GLKit.GLKTextureLoaderError.Code.init(rawValue:OpenGL.GLuint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9459(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKTextureTarget.init(rawValue:OpenGL.GLenum)", { GLKTextureTarget(rawValue: $0) } as @Sendable (OpenGL.GLenum) -> GLKTextureTarget?)
    } else {
        try обработать("GLKit.GLKTextureTarget.init(rawValue:OpenGL.GLenum)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9465(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GLKit.GLKVertexAttrib.init(rawValue:OpenGL.GLint)", { GLKVertexAttrib(rawValue: $0) } as @Sendable (OpenGL.GLint) -> GLKVertexAttrib?)
    } else {
        try обработать("GLKit.GLKVertexAttrib.init(rawValue:OpenGL.GLint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
