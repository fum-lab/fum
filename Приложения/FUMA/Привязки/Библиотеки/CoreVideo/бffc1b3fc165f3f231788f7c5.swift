// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func бffc1b3fc165f3f231788f7c5() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreVideo.COREVIDEO_USE_EAGLCONTEXT_CLASS_IN_API() get", "Int32", "{ CoreVideo.COREVIDEO_USE_EAGLCONTEXT_CLASS_IN_API } as @Sendable () -> Int32", { CoreVideo.COREVIDEO_USE_EAGLCONTEXT_CLASS_IN_API } as @Sendable () -> Int32)
        добавить("CoreVideo.CVOpenGLESTextureCache.!=(CVOpenGLESTextureCache,CVOpenGLESTextureCache)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CVOpenGLESTextureCache, CVOpenGLESTextureCache) -> Bool", { $0 != $1 } as @MainActor @Sendable (CVOpenGLESTextureCache, CVOpenGLESTextureCache) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLESTextureCache.==(CVOpenGLESTextureCache,CVOpenGLESTextureCache)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CVOpenGLESTextureCache, CVOpenGLESTextureCache) -> Bool", { $0 == $1 } as @MainActor @Sendable (CVOpenGLESTextureCache, CVOpenGLESTextureCache) -> Bool, главныйАктор: true)
        добавить("CoreVideo.CVOpenGLESTextureCache.hashValue(CVOpenGLESTextureCache)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CVOpenGLESTextureCache) -> Int", { $0.hashValue } as @MainActor @Sendable (CVOpenGLESTextureCache) -> Int, главныйАктор: true)
    }
}
