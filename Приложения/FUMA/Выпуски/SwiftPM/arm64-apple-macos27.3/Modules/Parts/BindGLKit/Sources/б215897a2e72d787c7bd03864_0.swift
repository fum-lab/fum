// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GLKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б215897a2e72d787c7bd03864_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GLKit.GLKTextureLoaderApplyPremultiplication() get", "String", "{ GLKit.GLKTextureLoaderApplyPremultiplication } as @Sendable () -> String", { GLKit.GLKTextureLoaderApplyPremultiplication } as @Sendable () -> String)
        добавить("GLKit.GLKTextureLoaderGenerateMipmaps() get", "String", "{ GLKit.GLKTextureLoaderGenerateMipmaps } as @Sendable () -> String", { GLKit.GLKTextureLoaderGenerateMipmaps } as @Sendable () -> String)
        добавить("GLKit.GLKTextureLoaderOriginBottomLeft() get", "String", "{ GLKit.GLKTextureLoaderOriginBottomLeft } as @Sendable () -> String", { GLKit.GLKTextureLoaderOriginBottomLeft } as @Sendable () -> String)
    }
}
#endif
