// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MediaExtension

extension КаталогAPI {
    mutating func модуль502() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaExtension.MEDecodeFrameStatus.rawAttachmentValueRepresentation(MEDecodeFrameStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEDecodeFrameStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEDecodeFrameStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaExtension.MEError.Code.rawAttachmentValueRepresentation(MEError.Code)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEError.Code) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEError.Code) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaExtension.MEFileInfo.FragmentsStatus.rawAttachmentValueRepresentation(MEFileInfo.FragmentsStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFileInfo.FragmentsStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFileInfo.FragmentsStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaExtension.MEFormatReaderParseAdditionalFragmentsStatus.rawAttachmentValueRepresentation(MEFormatReaderParseAdditionalFragmentsStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFormatReaderParseAdditionalFragmentsStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFormatReaderParseAdditionalFragmentsStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
