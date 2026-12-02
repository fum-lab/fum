// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import FamilyControls
import Foundation

extension КаталогAPI {
    mutating func б20a26adbc16f71f8d65d7182() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FamilyControls.AuthorizationStatus.rawAttachmentValueRepresentation(AuthorizationStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AuthorizationStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AuthorizationStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("FamilyControls.FamilyControlsError.rawAttachmentValueRepresentation(FamilyControlsError)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FamilyControlsError) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FamilyControlsError) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("FamilyControls.FamilyControlsMember.rawAttachmentValueRepresentation(FamilyControlsMember)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FamilyControlsMember) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FamilyControlsMember) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
