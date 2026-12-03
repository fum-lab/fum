// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ModelIO
import simd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6a3129af41defd74d3e72d0e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ModelIO.MDLCheckerboardTexture.init(divisions:Float,name:String?,dimensions:simd.vector_int2,channelCount:Int32,channelEncoding:MDLTextureChannelEncoding,color1:CoreGraphics.CGColor,color2:CoreGraphics.CGColor)", "MDLCheckerboardTexture", "{ MDLCheckerboardTexture(divisions: $0, name: $1, dimensions: $2, channelCount: $3, channelEncoding: $4, color1: $5, color2: $6) } as @MainActor @Sendable (Float, String?, simd.vector_int2, Int32, MDLTextureChannelEncoding, CoreGraphics.CGColor, CoreGraphics.CGColor) -> MDLCheckerboardTexture", { MDLCheckerboardTexture(divisions: $0, name: $1, dimensions: $2, channelCount: $3, channelEncoding: $4, color1: $5, color2: $6) } as @MainActor @Sendable (Float, String?, simd.vector_int2, Int32, MDLTextureChannelEncoding, CoreGraphics.CGColor, CoreGraphics.CGColor) -> MDLCheckerboardTexture, зависимости: ["CoreGraphics", "simd"], главныйАктор: true)
        добавить("ModelIO.MDLColorSwatchTexture.init(colorGradientFrom:CoreGraphics.CGColor,to:CoreGraphics.CGColor,name:String?,textureDimensions:simd.vector_int2)", "MDLColorSwatchTexture", "{ MDLColorSwatchTexture(colorGradientFrom: $0, to: $1, name: $2, textureDimensions: $3) } as @MainActor @Sendable (CoreGraphics.CGColor, CoreGraphics.CGColor, String?, simd.vector_int2) -> MDLColorSwatchTexture", { MDLColorSwatchTexture(colorGradientFrom: $0, to: $1, name: $2, textureDimensions: $3) } as @MainActor @Sendable (CoreGraphics.CGColor, CoreGraphics.CGColor, String?, simd.vector_int2) -> MDLColorSwatchTexture, зависимости: ["CoreGraphics", "simd"], главныйАктор: true)
    }
}
#endif
