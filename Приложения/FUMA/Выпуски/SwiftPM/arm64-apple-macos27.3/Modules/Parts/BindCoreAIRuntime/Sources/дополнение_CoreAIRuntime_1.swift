// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAI
import CoreGraphics
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_CoreAIRuntime_1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAIRuntime.CVReadOnlyPixelBuffer.colorSpace(CoreVideo.CVReadOnlyPixelBuffer)", "CoreGraphics.CGColorSpace?", "{ $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?", { $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?, импорт: "CoreAI", зависимости: ["CoreGraphics", "CoreVideo"])
    }
}
#endif
