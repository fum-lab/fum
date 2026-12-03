// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SharedWithYou

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б058e428e1a3276bc8324e471_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWHighlightChangeEventTrigger.rawAttachmentValueRepresentation(SWHighlightChangeEventTrigger)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightChangeEventTrigger) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightChangeEventTrigger) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SharedWithYou.SWHighlightMembershipEventTrigger.rawAttachmentValueRepresentation(SWHighlightMembershipEventTrigger)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightMembershipEventTrigger) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightMembershipEventTrigger) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SharedWithYou.SWHighlightPersistenceEventTrigger.rawAttachmentValueRepresentation(SWHighlightPersistenceEventTrigger)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightPersistenceEventTrigger) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SWHighlightPersistenceEventTrigger) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
