// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou
import SharedWithYouCore

extension КаталогAPI {
    mutating func модуль498() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWCollaborationMetadata.suggestedFilename(SharedWithYouCore.SWCollaborationMetadata)", "String?", "{ $0.suggestedFilename } as @Sendable (SharedWithYouCore.SWCollaborationMetadata) -> String?", { $0.suggestedFilename } as @Sendable (SharedWithYouCore.SWCollaborationMetadata) -> String?, зависимости: ["SharedWithYouCore"])
        добавить("SharedWithYou.SWRemoveParticipantAlertController.init(participant:SharedWithYouCore.SWPerson,highlight:SWCollaborationHighlight)", "SWRemoveParticipantAlertController", "{ SWRemoveParticipantAlertController(participant: $0, highlight: $1) } as @MainActor @Sendable (SharedWithYouCore.SWPerson, SWCollaborationHighlight) -> SWRemoveParticipantAlertController", { SWRemoveParticipantAlertController(participant: $0, highlight: $1) } as @MainActor @Sendable (SharedWithYouCore.SWPerson, SWCollaborationHighlight) -> SWRemoveParticipantAlertController, зависимости: ["SharedWithYouCore"], главныйАктор: true)
    }
}
