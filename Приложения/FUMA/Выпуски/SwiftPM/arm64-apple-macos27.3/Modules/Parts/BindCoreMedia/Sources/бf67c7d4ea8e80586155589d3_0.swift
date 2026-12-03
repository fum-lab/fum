// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import CoreMedia
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf67c7d4ea8e80586155589d3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CVReadOnlyPixelBuffer.colorSpace(CoreVideo.CVReadOnlyPixelBuffer)", "CoreGraphics.CGColorSpace?", "{ $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?", { $0.colorSpace } as @Sendable (CoreVideo.CVReadOnlyPixelBuffer) -> CoreGraphics.CGColorSpace?, зависимости: ["CoreGraphics", "CoreVideo"])
    }
}
#endif
