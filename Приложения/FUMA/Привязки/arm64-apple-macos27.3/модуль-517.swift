// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import MetalKit

extension КаталогAPI {
    mutating func модуль517() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKView.colorspace(MTKView)", "CoreGraphics.CGColorSpace?", "{ $0.colorspace } as @MainActor @Sendable (MTKView) -> CoreGraphics.CGColorSpace?", { $0.colorspace } as @MainActor @Sendable (MTKView) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("MetalKit.MTKView.colorspace(MTKView,CoreGraphics.CGColorSpace?) set", "Void", "{ $0.colorspace = $1 } as @MainActor @Sendable (inout MTKView, CoreGraphics.CGColorSpace?) -> Void", { $0.colorspace = $1 } as @MainActor @Sendable (inout MTKView, CoreGraphics.CGColorSpace?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
