// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5231451ed370ed455ac9b862_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreVideo.CVDisplayLink.!=(CVDisplayLink,CVDisplayLink)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CVDisplayLink, CVDisplayLink) -> Bool", { $0 != $1 } as @MainActor @Sendable (CVDisplayLink, CVDisplayLink) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVDisplayLink.==(CVDisplayLink,CVDisplayLink)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CVDisplayLink, CVDisplayLink) -> Bool", { $0 == $1 } as @MainActor @Sendable (CVDisplayLink, CVDisplayLink) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVDisplayLink.hashValue(CVDisplayLink)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CVDisplayLink) -> Int", { $0.hashValue } as @MainActor @Sendable (CVDisplayLink) -> Int, главныйАктор: true)
        добавить("CoreVideo.CVGetCurrentHostTime()", "UInt64", "CoreVideo.CVGetCurrentHostTime as @Sendable () -> UInt64", CoreVideo.CVGetCurrentHostTime as @Sendable () -> UInt64)
        добавить("CoreVideo.CVGetHostClockFrequency()", "Double", "CoreVideo.CVGetHostClockFrequency as @Sendable () -> Double", CoreVideo.CVGetHostClockFrequency as @Sendable () -> Double)
        добавить("CoreVideo.CVGetHostClockMinimumTimeDelta()", "UInt32", "CoreVideo.CVGetHostClockMinimumTimeDelta as @Sendable () -> UInt32", CoreVideo.CVGetHostClockMinimumTimeDelta as @Sendable () -> UInt32)
        добавить("CoreVideo.CVOpenGLBufferPool.!=(CVOpenGLBufferPool,CVOpenGLBufferPool)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CVOpenGLBufferPool, CVOpenGLBufferPool) -> Bool", { $0 != $1 } as @MainActor @Sendable (CVOpenGLBufferPool, CVOpenGLBufferPool) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLBufferPool.==(CVOpenGLBufferPool,CVOpenGLBufferPool)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CVOpenGLBufferPool, CVOpenGLBufferPool) -> Bool", { $0 == $1 } as @MainActor @Sendable (CVOpenGLBufferPool, CVOpenGLBufferPool) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLBufferPool.hashValue(CVOpenGLBufferPool)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CVOpenGLBufferPool) -> Int", { $0.hashValue } as @MainActor @Sendable (CVOpenGLBufferPool) -> Int, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLTextureCache.!=(CVOpenGLTextureCache,CVOpenGLTextureCache)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CVOpenGLTextureCache, CVOpenGLTextureCache) -> Bool", { $0 != $1 } as @MainActor @Sendable (CVOpenGLTextureCache, CVOpenGLTextureCache) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLTextureCache.==(CVOpenGLTextureCache,CVOpenGLTextureCache)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CVOpenGLTextureCache, CVOpenGLTextureCache) -> Bool", { $0 == $1 } as @MainActor @Sendable (CVOpenGLTextureCache, CVOpenGLTextureCache) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLTextureCache.hashValue(CVOpenGLTextureCache)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CVOpenGLTextureCache) -> Int", { $0.hashValue } as @MainActor @Sendable (CVOpenGLTextureCache) -> Int, главныйАктор: true)
    }
}
#endif
