// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б548808c9cb599bd86b5f2953_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreVideo.kCVImageBufferPostDecodeProcessingFrameMetadataKey() get", "CoreFoundation.CFString", "{ CoreVideo.kCVImageBufferPostDecodeProcessingFrameMetadataKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreVideo.kCVImageBufferPostDecodeProcessingFrameMetadataKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreVideo.kCVImageBufferPostDecodeProcessingSequenceMetadataKey() get", "CoreFoundation.CFString", "{ CoreVideo.kCVImageBufferPostDecodeProcessingSequenceMetadataKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreVideo.kCVImageBufferPostDecodeProcessingSequenceMetadataKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreVideo.kCVPixelBufferIOSurfaceOpenGLFBOCompatibilityKey() get", "CoreFoundation.CFString", "{ CoreVideo.kCVPixelBufferIOSurfaceOpenGLFBOCompatibilityKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreVideo.kCVPixelBufferIOSurfaceOpenGLFBOCompatibilityKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreVideo.kCVPixelBufferIOSurfaceOpenGLTextureCompatibilityKey() get", "CoreFoundation.CFString", "{ CoreVideo.kCVPixelBufferIOSurfaceOpenGLTextureCompatibilityKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreVideo.kCVPixelBufferIOSurfaceOpenGLTextureCompatibilityKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreVideo.kCVPixelBufferOpenGLTextureCacheCompatibilityKey() get", "CoreFoundation.CFString", "{ CoreVideo.kCVPixelBufferOpenGLTextureCacheCompatibilityKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreVideo.kCVPixelBufferOpenGLTextureCacheCompatibilityKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
