// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreAI
import CoreGraphics
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.colorSpace(CoreVideo.CVReadOnlyPixelBuffer)", "CoreGraphics.CGColorSpace?", "{ $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?", { $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?, импорт: "CoreAI", зависимости: ["CoreGraphics", "CoreVideo"])
    }
}
