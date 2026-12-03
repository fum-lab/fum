// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreAI
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAIDelegates.AIModelCache.Policy.PurgeConditions.rawAttachmentValueRepresentation(AIModelCache.Policy.PurgeConditions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AIModelCache.Policy.PurgeConditions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AIModelCache.Policy.PurgeConditions) -> CoreVideo.CVAttachmentRawValue, импорт: "CoreAI", зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
