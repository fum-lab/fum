// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreGraphics
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa8f9532e9859b41c972e7877_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSBezierPath.cgPath(NSBezierPath)", "CoreGraphics.CGPath", "{ $0.cgPath } as @MainActor @Sendable (NSBezierPath) -> CoreGraphics.CGPath", { $0.cgPath } as @MainActor @Sendable (NSBezierPath) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("AppKit.NSBezierPath.cgPath(NSBezierPath,CoreGraphics.CGPath) set", "Void", "{ $0.cgPath = $1 } as @MainActor @Sendable (inout NSBezierPath, CoreGraphics.CGPath) -> Void", { $0.cgPath = $1 } as @MainActor @Sendable (inout NSBezierPath, CoreGraphics.CGPath) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSBezierPath.init(cgPath:CoreGraphics.CGPath)", "NSBezierPath", "{ NSBezierPath(cgPath: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> NSBezierPath", { NSBezierPath(cgPath: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> NSBezierPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSBitmapImageRep.cgImage(NSBitmapImageRep)", "CoreGraphics.CGImage?", "{ $0.cgImage } as @MainActor @Sendable (NSBitmapImageRep) -> CoreGraphics.CGImage?", { $0.cgImage } as @MainActor @Sendable (NSBitmapImageRep) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSBitmapImageRep.init(cgImage:CoreGraphics.CGImage)", "NSBitmapImageRep", "{ NSBitmapImageRep(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> NSBitmapImageRep", { NSBitmapImageRep(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> NSBitmapImageRep, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSColor.cgColor(NSColor)", "CoreGraphics.CGColor", "{ $0.cgColor } as @Sendable (NSColor) -> CoreGraphics.CGColor", { $0.cgColor } as @Sendable (NSColor) -> CoreGraphics.CGColor, зависимости: ["CoreGraphics"])
        добавить("AppKit.NSColor.init(cgColor:CoreGraphics.CGColor)", "NSColor?", "{ NSColor(cgColor: $0) } as @Sendable (CoreGraphics.CGColor) -> NSColor?", { NSColor(cgColor: $0) } as @Sendable (CoreGraphics.CGColor) -> NSColor?, зависимости: ["CoreGraphics"])
        добавить("AppKit.NSColorSpace.cgColorSpace(NSColorSpace)", "CoreGraphics.CGColorSpace?", "{ $0.cgColorSpace } as @Sendable (NSColorSpace) -> CoreGraphics.CGColorSpace?", { $0.cgColorSpace } as @Sendable (NSColorSpace) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics"])
        добавить("AppKit.NSColorSpace.init(cgColorSpace:CoreGraphics.CGColorSpace)", "NSColorSpace?", "{ NSColorSpace(cgColorSpace: $0) } as @Sendable (CoreGraphics.CGColorSpace) -> NSColorSpace?", { NSColorSpace(cgColorSpace: $0) } as @Sendable (CoreGraphics.CGColorSpace) -> NSColorSpace?, зависимости: ["CoreGraphics"])
        добавить("AppKit.NSEvent.cgEvent(NSEvent)", "CoreGraphics.CGEvent?", "{ $0.cgEvent } as @MainActor @Sendable (NSEvent) -> CoreGraphics.CGEvent?", { $0.cgEvent } as @MainActor @Sendable (NSEvent) -> CoreGraphics.CGEvent?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSEvent.init(cgEvent:CoreGraphics.CGEvent)", "NSEvent?", "{ NSEvent(cgEvent: $0) } as @MainActor @Sendable (CoreGraphics.CGEvent) -> NSEvent?", { NSEvent(cgEvent: $0) } as @MainActor @Sendable (CoreGraphics.CGEvent) -> NSEvent?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSGraphicsContext.cgContext(NSGraphicsContext)", "CoreGraphics.CGContext", "{ $0.cgContext } as @MainActor @Sendable (NSGraphicsContext) -> CoreGraphics.CGContext", { $0.cgContext } as @MainActor @Sendable (NSGraphicsContext) -> CoreGraphics.CGContext, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSGraphicsContext.init(cgContext:CoreGraphics.CGContext,flipped:Bool)", "NSGraphicsContext", "{ NSGraphicsContext(cgContext: $0, flipped: $1) } as @MainActor @Sendable (CoreGraphics.CGContext, Bool) -> NSGraphicsContext", { NSGraphicsContext(cgContext: $0, flipped: $1) } as @MainActor @Sendable (CoreGraphics.CGContext, Bool) -> NSGraphicsContext, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSImage.init(cgImage:CoreGraphics.CGImage,size:Foundation.NSSize)", "NSImage", "{ NSImage(cgImage: $0, size: $1) } as @Sendable (CoreGraphics.CGImage, Foundation.NSSize) -> NSImage", { NSImage(cgImage: $0, size: $1) } as @Sendable (CoreGraphics.CGImage, Foundation.NSSize) -> NSImage, зависимости: ["CoreGraphics"])
        добавить("AppKit.NSScreen.cgDirectDisplayID(NSScreen)", "CoreGraphics.CGDirectDisplayID?", "{ $0.cgDirectDisplayID } as @MainActor @Sendable (NSScreen) -> CoreGraphics.CGDirectDisplayID?", { $0.cgDirectDisplayID } as @MainActor @Sendable (NSScreen) -> CoreGraphics.CGDirectDisplayID?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSTextLayoutFragment.draw(NSTextLayoutFragment,CGPoint,CoreGraphics.CGContext)", "Void", "{ $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLayoutFragment, CGPoint, CoreGraphics.CGContext) -> Void", { $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLayoutFragment, CGPoint, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSTextLineFragment.draw(NSTextLineFragment,CGPoint,CoreGraphics.CGContext)", "Void", "{ $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLineFragment, CGPoint, CoreGraphics.CGContext) -> Void", { $0.draw(at: $1, in: $2) } as @MainActor @Sendable (NSTextLineFragment, CGPoint, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSTextPreview.init(snapshotImage:CoreGraphics.CGImage,presentationFrame:Foundation.NSRect)", "NSTextPreview", "{ NSTextPreview(snapshotImage: $0, presentationFrame: $1) } as @MainActor @Sendable (CoreGraphics.CGImage, Foundation.NSRect) -> NSTextPreview", { NSTextPreview(snapshotImage: $0, presentationFrame: $1) } as @MainActor @Sendable (CoreGraphics.CGImage, Foundation.NSRect) -> NSTextPreview, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSTextPreview.init(snapshotImage:CoreGraphics.CGImage,presentationFrame:Foundation.NSRect,candidateRects:[Foundation.NSValue])", "NSTextPreview", "{ NSTextPreview(snapshotImage: $0, presentationFrame: $1, candidateRects: $2) } as @MainActor @Sendable (CoreGraphics.CGImage, Foundation.NSRect, [Foundation.NSValue]) -> NSTextPreview", { NSTextPreview(snapshotImage: $0, presentationFrame: $1, candidateRects: $2) } as @MainActor @Sendable (CoreGraphics.CGImage, Foundation.NSRect, [Foundation.NSValue]) -> NSTextPreview, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("AppKit.NSTextPreview.previewImage(NSTextPreview)", "CoreGraphics.CGImage", "{ $0.previewImage } as @MainActor @Sendable (NSTextPreview) -> CoreGraphics.CGImage", { $0.previewImage } as @MainActor @Sendable (NSTextPreview) -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
