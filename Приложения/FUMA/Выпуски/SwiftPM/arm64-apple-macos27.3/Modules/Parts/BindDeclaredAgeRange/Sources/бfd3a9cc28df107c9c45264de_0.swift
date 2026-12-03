// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import DeclaredAgeRange
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfd3a9cc28df107c9c45264de_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeclaredAgeRange.AgeRangeService.ParentalControls.rawAttachmentValueRepresentation(AgeRangeService.ParentalControls)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AgeRangeService.ParentalControls) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AgeRangeService.ParentalControls) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
