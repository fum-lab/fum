// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import FoundationModels

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdbed0dad36d703c0271a2426_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationModels.Transcript.ImageAttachment.ciImage(Transcript.ImageAttachment)", "CoreImage.CIImage", "{ $0.ciImage } as @Sendable (Transcript.ImageAttachment) -> CoreImage.CIImage", { $0.ciImage } as @Sendable (Transcript.ImageAttachment) -> CoreImage.CIImage, зависимости: ["CoreImage"])
    }
}
#endif
