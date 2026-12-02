// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocationUI
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func бcb4dda0af54f699930efbdb8() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreLocationUI.CLLocationButtonIcon.rawAttachmentValueRepresentation(CLLocationButtonIcon)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CLLocationButtonIcon) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CLLocationButtonIcon) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CoreLocationUI.CLLocationButtonLabel.rawAttachmentValueRepresentation(CLLocationButtonLabel)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CLLocationButtonLabel) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CLLocationButtonLabel) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
