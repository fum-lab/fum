// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бae56800c71f79ea2f8c2dac9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreVideo.CVMutablePixelBuffer.colorSpace(CVMutablePixelBuffer)", "CoreGraphics.CGColorSpace?", "{ $0.значение.colorSpace } as @MainActor @Sendable (ВладелецAPI<CVMutablePixelBuffer>) -> CoreGraphics.CGColorSpace?", { $0.значение.colorSpace } as @MainActor @Sendable (ВладелецAPI<CVMutablePixelBuffer>) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("CoreVideo.CVReadOnlyPixelBuffer.colorSpace(CVReadOnlyPixelBuffer)", "CoreGraphics.CGColorSpace?", "{ $0.colorSpace } as @Sendable (CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?", { $0.colorSpace } as @Sendable (CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics"])
    }
}
#endif
