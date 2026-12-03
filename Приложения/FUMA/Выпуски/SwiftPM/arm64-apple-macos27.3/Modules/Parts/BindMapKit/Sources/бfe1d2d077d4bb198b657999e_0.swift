// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import MapKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfe1d2d077d4bb198b657999e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKOverlayPathRenderer.applyFillProperties(MKOverlayPathRenderer,CoreGraphics.CGContext,MKZoomScale)", "Void", "{ $0.applyFillProperties(to: $1, atZoomScale: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGContext, MKZoomScale) -> Void", { $0.applyFillProperties(to: $1, atZoomScale: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGContext, MKZoomScale) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("MapKit.MKOverlayPathRenderer.applyStrokeProperties(MKOverlayPathRenderer,CoreGraphics.CGContext,MKZoomScale)", "Void", "{ $0.applyStrokeProperties(to: $1, atZoomScale: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGContext, MKZoomScale) -> Void", { $0.applyStrokeProperties(to: $1, atZoomScale: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGContext, MKZoomScale) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("MapKit.MKOverlayPathRenderer.fillPath(MKOverlayPathRenderer,CoreGraphics.CGPath,CoreGraphics.CGContext)", "Void", "{ $0.fillPath($1, in: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGPath, CoreGraphics.CGContext) -> Void", { $0.fillPath($1, in: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGPath, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("MapKit.MKOverlayPathRenderer.strokePath(MKOverlayPathRenderer,CoreGraphics.CGPath,CoreGraphics.CGContext)", "Void", "{ $0.strokePath($1, in: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGPath, CoreGraphics.CGContext) -> Void", { $0.strokePath($1, in: $2) } as @MainActor @Sendable (MKOverlayPathRenderer, CoreGraphics.CGPath, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("MapKit.MKOverlayRenderer.draw(MKOverlayRenderer,MKMapRect,MKZoomScale,CoreGraphics.CGContext)", "Void", "{ $0.draw($1, zoomScale: $2, in: $3) } as @MainActor @Sendable (MKOverlayRenderer, MKMapRect, MKZoomScale, CoreGraphics.CGContext) -> Void", { $0.draw($1, zoomScale: $2, in: $3) } as @MainActor @Sendable (MKOverlayRenderer, MKMapRect, MKZoomScale, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
