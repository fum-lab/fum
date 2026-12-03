// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import MetalKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6a56e5a819a22e14556966dc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKView.colorspace(MTKView)", "CoreGraphics.CGColorSpace?", "{ $0.colorspace } as @MainActor @Sendable (MTKView) -> CoreGraphics.CGColorSpace?", { $0.colorspace } as @MainActor @Sendable (MTKView) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("MetalKit.MTKView.colorspace(MTKView,CoreGraphics.CGColorSpace?) set", "Void", "{ $0.colorspace = $1 } as @MainActor @Sendable (inout MTKView, CoreGraphics.CGColorSpace?) -> Void", { $0.colorspace = $1 } as @MainActor @Sendable (inout MTKView, CoreGraphics.CGColorSpace?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
