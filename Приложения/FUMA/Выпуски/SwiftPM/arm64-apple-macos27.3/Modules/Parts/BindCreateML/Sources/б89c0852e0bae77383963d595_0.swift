// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б89c0852e0bae77383963d595_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLPhase.rawAttachmentValueRepresentation(MLPhase)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLPhase) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLPhase) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CreateML.MLProgress.Metric.rawAttachmentValueRepresentation(MLProgress.Metric)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLProgress.Metric) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLProgress.Metric) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
