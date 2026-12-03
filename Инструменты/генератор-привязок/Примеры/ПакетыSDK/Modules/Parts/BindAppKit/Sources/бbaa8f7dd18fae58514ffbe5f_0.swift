// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreImage
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbaa8f7dd18fae58514ffbe5f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSBitmapImageRep.init(ciImage:CoreImage.CIImage)", "NSBitmapImageRep", "{ NSBitmapImageRep(ciImage: $0) } as @MainActor @Sendable (CoreImage.CIImage) -> NSBitmapImageRep", { NSBitmapImageRep(ciImage: $0) } as @MainActor @Sendable (CoreImage.CIImage) -> NSBitmapImageRep, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AppKit.NSCIImageRep.ciImage(NSCIImageRep)", "CoreImage.CIImage", "{ $0.ciImage } as @MainActor @Sendable (NSCIImageRep) -> CoreImage.CIImage", { $0.ciImage } as @MainActor @Sendable (NSCIImageRep) -> CoreImage.CIImage, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AppKit.NSCIImageRep.init(ciImage:CoreImage.CIImage)", "NSCIImageRep", "{ NSCIImageRep(ciImage: $0) } as @MainActor @Sendable (CoreImage.CIImage) -> NSCIImageRep", { NSCIImageRep(ciImage: $0) } as @MainActor @Sendable (CoreImage.CIImage) -> NSCIImageRep, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AppKit.NSColor.init(ciColor:CoreImage.CIColor)", "NSColor", "{ NSColor(ciColor: $0) } as @Sendable (CoreImage.CIColor) -> NSColor", { NSColor(ciColor: $0) } as @Sendable (CoreImage.CIColor) -> NSColor, зависимости: ["CoreImage"])
        добавить("AppKit.NSGraphicsContext.ciContext(NSGraphicsContext)", "CoreImage.CIContext?", "{ $0.ciContext } as @MainActor @Sendable (NSGraphicsContext) -> CoreImage.CIContext?", { $0.ciContext } as @MainActor @Sendable (NSGraphicsContext) -> CoreImage.CIContext?, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AppKit.NSView.backgroundFilters(NSView)", "[CoreImage.CIFilter]", "{ $0.backgroundFilters } as @MainActor @Sendable (NSView) -> [CoreImage.CIFilter]", { $0.backgroundFilters } as @MainActor @Sendable (NSView) -> [CoreImage.CIFilter], зависимости: ["CoreImage"], главныйАктор: true)
        добавитьИзменение("AppKit.NSView.backgroundFilters(NSView,[CoreImage.CIFilter]) set", "Void", "{ $0.backgroundFilters = $1 } as @MainActor @Sendable (inout NSView, [CoreImage.CIFilter]) -> Void", { $0.backgroundFilters = $1 } as @MainActor @Sendable (inout NSView, [CoreImage.CIFilter]) -> Void, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AppKit.NSView.compositingFilter(NSView)", "CoreImage.CIFilter?", "{ $0.compositingFilter } as @MainActor @Sendable (NSView) -> CoreImage.CIFilter?", { $0.compositingFilter } as @MainActor @Sendable (NSView) -> CoreImage.CIFilter?, зависимости: ["CoreImage"], главныйАктор: true)
        добавитьИзменение("AppKit.NSView.compositingFilter(NSView,CoreImage.CIFilter?) set", "Void", "{ $0.compositingFilter = $1 } as @MainActor @Sendable (inout NSView, CoreImage.CIFilter?) -> Void", { $0.compositingFilter = $1 } as @MainActor @Sendable (inout NSView, CoreImage.CIFilter?) -> Void, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AppKit.NSView.contentFilters(NSView)", "[CoreImage.CIFilter]", "{ $0.contentFilters } as @MainActor @Sendable (NSView) -> [CoreImage.CIFilter]", { $0.contentFilters } as @MainActor @Sendable (NSView) -> [CoreImage.CIFilter], зависимости: ["CoreImage"], главныйАктор: true)
        добавитьИзменение("AppKit.NSView.contentFilters(NSView,[CoreImage.CIFilter]) set", "Void", "{ $0.contentFilters = $1 } as @MainActor @Sendable (inout NSView, [CoreImage.CIFilter]) -> Void", { $0.contentFilters = $1 } as @MainActor @Sendable (inout NSView, [CoreImage.CIFilter]) -> Void, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
#endif
