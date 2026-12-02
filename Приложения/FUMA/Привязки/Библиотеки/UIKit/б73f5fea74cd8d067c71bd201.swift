// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import UIKit

extension КаталогAPI {
    mutating func б73f5fea74cd8d067c71bd201() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.NSTextLayoutFragment.draw(NSTextLayoutFragment,CGPoint,CoreGraphics.CGContext)", "Void", "{ $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLayoutFragment, CGPoint, CoreGraphics.CGContext) -> Void", { $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLayoutFragment, CGPoint, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.NSTextLineFragment.draw(NSTextLineFragment,CGPoint,CoreGraphics.CGContext)", "Void", "{ $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLineFragment, CGPoint, CoreGraphics.CGContext) -> Void", { $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLineFragment, CGPoint, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIBezierPath.cgPath(UIBezierPath)", "CoreGraphics.CGPath", "{ $0.cgPath } as @MainActor @Sendable (UIBezierPath) -> CoreGraphics.CGPath", { $0.cgPath } as @MainActor @Sendable (UIBezierPath) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("UIKit.UIBezierPath.cgPath(UIBezierPath,CoreGraphics.CGPath) set", "Void", "{ $0.cgPath = $1 } as @MainActor @Sendable (inout UIBezierPath, CoreGraphics.CGPath) -> Void", { $0.cgPath = $1 } as @MainActor @Sendable (inout UIBezierPath, CoreGraphics.CGPath) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIBezierPath.init(cgPath:CoreGraphics.CGPath)", "UIBezierPath", "{ UIBezierPath(cgPath: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> UIBezierPath", { UIBezierPath(cgPath: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> UIBezierPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIColor.cgColor(UIColor)", "CoreGraphics.CGColor", "{ $0.cgColor } as @Sendable (UIColor) -> CoreGraphics.CGColor", { $0.cgColor } as @Sendable (UIColor) -> CoreGraphics.CGColor, зависимости: ["CoreGraphics"])
        добавить("UIKit.UIColor.init(cgColor:CoreGraphics.CGColor)", "UIColor", "{ UIColor(cgColor: $0) } as @Sendable (CoreGraphics.CGColor) -> UIColor", { UIColor(cgColor: $0) } as @Sendable (CoreGraphics.CGColor) -> UIColor, зависимости: ["CoreGraphics"])
        добавить("UIKit.UIGraphicsGetCurrentContext()", "CoreGraphics.CGContext?", "UIKit.UIGraphicsGetCurrentContext as @MainActor @Sendable () -> CoreGraphics.CGContext?", UIKit.UIGraphicsGetCurrentContext as @MainActor @Sendable () -> CoreGraphics.CGContext?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIGraphicsPushContext(CoreGraphics.CGContext)", "Void", "UIKit.UIGraphicsPushContext as @MainActor @Sendable (CoreGraphics.CGContext) -> Void", UIKit.UIGraphicsPushContext as @MainActor @Sendable (CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIGraphicsRenderer.context(with:UIGraphicsRendererFormat)", "CoreGraphics.CGContext?", "{ UIGraphicsRenderer.context(with: $0) } as @MainActor @Sendable (UIGraphicsRendererFormat) -> CoreGraphics.CGContext?", { UIGraphicsRenderer.context(with: $0) } as @MainActor @Sendable (UIGraphicsRendererFormat) -> CoreGraphics.CGContext?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIGraphicsRenderer.prepare(CoreGraphics.CGContext,with:UIGraphicsRendererContext)", "Void", "{ UIGraphicsRenderer.prepare($0, with: $1) } as @MainActor @Sendable (CoreGraphics.CGContext, UIGraphicsRendererContext) -> Void", { UIGraphicsRenderer.prepare($0, with: $1) } as @MainActor @Sendable (CoreGraphics.CGContext, UIGraphicsRendererContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIGraphicsRendererContext.cgContext(UIGraphicsRendererContext)", "CoreGraphics.CGContext", "{ $0.cgContext } as @MainActor @Sendable (UIGraphicsRendererContext) -> CoreGraphics.CGContext", { $0.cgContext } as @MainActor @Sendable (UIGraphicsRendererContext) -> CoreGraphics.CGContext, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("UIKit.UIImage.cgImage(UIImage)", "CoreGraphics.CGImage?", "{ $0.cgImage } as @Sendable (UIImage) -> CoreGraphics.CGImage?", { $0.cgImage } as @Sendable (UIImage) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"])
        добавить("UIKit.UIImage.init(cgImage:CoreGraphics.CGImage)", "UIImage", "{ UIImage(cgImage: $0) } as @Sendable (CoreGraphics.CGImage) -> UIImage", { UIImage(cgImage: $0) } as @Sendable (CoreGraphics.CGImage) -> UIImage, зависимости: ["CoreGraphics"])
        добавить("UIKit.UIImage.init(cgImage:CoreGraphics.CGImage,scale:CGFloat,orientation:UIImage.Orientation)", "UIImage", "{ UIImage(cgImage: $0, scale: $1, orientation: $2) } as @Sendable (CoreGraphics.CGImage, CGFloat, UIImage.Orientation) -> UIImage", { UIImage(cgImage: $0, scale: $1, orientation: $2) } as @Sendable (CoreGraphics.CGImage, CGFloat, UIImage.Orientation) -> UIImage, зависимости: ["CoreGraphics"])
    }
}
