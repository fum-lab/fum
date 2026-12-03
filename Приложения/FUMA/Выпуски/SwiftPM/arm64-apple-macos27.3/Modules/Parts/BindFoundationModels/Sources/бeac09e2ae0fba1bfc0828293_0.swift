// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import FoundationModels

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бeac09e2ae0fba1bfc0828293_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationModels.Transcript.ImageAttachment.cgImage(Transcript.ImageAttachment)", "CoreGraphics.CGImage", "{ $0.cgImage } as @Sendable (Transcript.ImageAttachment) -> CoreGraphics.CGImage", { $0.cgImage } as @Sendable (Transcript.ImageAttachment) -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"])
    }
}
#endif
