// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func бdc889606ee9f52ad80f74c3e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AuthenticationServices.ASGeneratedPassword.Kind.rawAttachmentValueRepresentation(ASGeneratedPassword.Kind)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASGeneratedPassword.Kind) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASGeneratedPassword.Kind) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AuthenticationServices.ASSavePasswordRequest.Event.rawAttachmentValueRepresentation(ASSavePasswordRequest.Event)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASSavePasswordRequest.Event) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ASSavePasswordRequest.Event) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
