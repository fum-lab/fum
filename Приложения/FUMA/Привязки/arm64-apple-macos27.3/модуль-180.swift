// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import CoreMedia
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func модуль180() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CVReadOnlyPixelBuffer.colorSpace(CoreVideo.CVReadOnlyPixelBuffer)", "CoreGraphics.CGColorSpace?", "{ $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?", { $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics", "CoreVideo"])
    }
}
