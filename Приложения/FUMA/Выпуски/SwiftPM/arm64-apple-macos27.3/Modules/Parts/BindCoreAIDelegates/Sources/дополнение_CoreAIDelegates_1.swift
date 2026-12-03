// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAI
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_CoreAIDelegates_1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAIDelegates.AIModelCache.Policy.PurgeConditions.rawAttachmentValueRepresentation(AIModelCache.Policy.PurgeConditions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AIModelCache.Policy.PurgeConditions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AIModelCache.Policy.PurgeConditions) -> CoreVideo.CVAttachmentRawValue, импорт: "CoreAI", зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
