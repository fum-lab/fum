// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreGraphics
import Foundation
import ImageIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бedbb0c2e6704b765d9b6f0cf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageIO.CGImageDestinationAddImage(CGImageDestination,CoreGraphics.CGImage,CoreFoundation.CFDictionary?)", "Void", "ImageIO.CGImageDestinationAddImage as @MainActor @Sendable (CGImageDestination, CoreGraphics.CGImage, CoreFoundation.CFDictionary?) -> Void", ImageIO.CGImageDestinationAddImage as @MainActor @Sendable (CGImageDestination, CoreGraphics.CGImage, CoreFoundation.CFDictionary?) -> Void, зависимости: ["CoreFoundation", "CoreGraphics"], главныйАктор: true)
        добавить("ImageIO.CGImageDestinationAddImageAndMetadata(CGImageDestination,CoreGraphics.CGImage,CGImageMetadata?,CoreFoundation.CFDictionary?)", "Void", "ImageIO.CGImageDestinationAddImageAndMetadata as @MainActor @Sendable (CGImageDestination, CoreGraphics.CGImage, CGImageMetadata?, CoreFoundation.CFDictionary?) -> Void", ImageIO.CGImageDestinationAddImageAndMetadata as @MainActor @Sendable (CGImageDestination, CoreGraphics.CGImage, CGImageMetadata?, CoreFoundation.CFDictionary?) -> Void, зависимости: ["CoreFoundation", "CoreGraphics"], главныйАктор: true)
        добавить("ImageIO.CGImageDestinationCreateWithDataConsumer(CoreGraphics.CGDataConsumer,CoreFoundation.CFString,Int,CoreFoundation.CFDictionary?)", "CGImageDestination?", "ImageIO.CGImageDestinationCreateWithDataConsumer as @MainActor @Sendable (CoreGraphics.CGDataConsumer, CoreFoundation.CFString, Int, CoreFoundation.CFDictionary?) -> CGImageDestination?", ImageIO.CGImageDestinationCreateWithDataConsumer as @MainActor @Sendable (CoreGraphics.CGDataConsumer, CoreFoundation.CFString, Int, CoreFoundation.CFDictionary?) -> CGImageDestination?, зависимости: ["CoreFoundation", "CoreGraphics"], главныйАктор: true)
        добавить("ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)", "CoreGraphics.CGImage?", "ImageIO.CGImageSourceCreateImageAtIndex as @MainActor @Sendable (CGImageSource, Int, CoreFoundation.CFDictionary?) -> CoreGraphics.CGImage?", ImageIO.CGImageSourceCreateImageAtIndex as @MainActor @Sendable (CGImageSource, Int, CoreFoundation.CFDictionary?) -> CoreGraphics.CGImage?, зависимости: ["CoreFoundation", "CoreGraphics"], главныйАктор: true)
        добавить("ImageIO.CGImageSourceCreateThumbnailAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)", "CoreGraphics.CGImage?", "ImageIO.CGImageSourceCreateThumbnailAtIndex as @MainActor @Sendable (CGImageSource, Int, CoreFoundation.CFDictionary?) -> CoreGraphics.CGImage?", ImageIO.CGImageSourceCreateThumbnailAtIndex as @MainActor @Sendable (CGImageSource, Int, CoreFoundation.CFDictionary?) -> CoreGraphics.CGImage?, зависимости: ["CoreFoundation", "CoreGraphics"], главныйАктор: true)
        добавить("ImageIO.CGImageSourceCreateWithDataProvider(CoreGraphics.CGDataProvider,CoreFoundation.CFDictionary?)", "CGImageSource?", "ImageIO.CGImageSourceCreateWithDataProvider as @MainActor @Sendable (CoreGraphics.CGDataProvider, CoreFoundation.CFDictionary?) -> CGImageSource?", ImageIO.CGImageSourceCreateWithDataProvider as @MainActor @Sendable (CoreGraphics.CGDataProvider, CoreFoundation.CFDictionary?) -> CGImageSource?, зависимости: ["CoreFoundation", "CoreGraphics"], главныйАктор: true)
    }
}
#endif
