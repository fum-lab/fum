// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MediaExtension

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0b53e715a1c25a1e0fa82ecb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaExtension.MEDecodeFrameStatus.rawAttachmentValueRepresentation(MEDecodeFrameStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEDecodeFrameStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEDecodeFrameStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaExtension.MEError.Code.rawAttachmentValueRepresentation(MEError.Code)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEError.Code) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEError.Code) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaExtension.MEFileInfo.FragmentsStatus.rawAttachmentValueRepresentation(MEFileInfo.FragmentsStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFileInfo.FragmentsStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFileInfo.FragmentsStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MediaExtension.MEFormatReaderParseAdditionalFragmentsStatus.rawAttachmentValueRepresentation(MEFormatReaderParseAdditionalFragmentsStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFormatReaderParseAdditionalFragmentsStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MEFormatReaderParseAdditionalFragmentsStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
