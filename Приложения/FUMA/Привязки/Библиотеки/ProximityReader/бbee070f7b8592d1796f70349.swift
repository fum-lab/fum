// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import ProximityReader

extension КаталогAPI {
    mutating func бbee070f7b8592d1796f70349() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ProximityReader.PaymentCardReader.Token.rawAttachmentValueRepresentation(PaymentCardReader.Token)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PaymentCardReader.Token) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PaymentCardReader.Token) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ProximityReader.PaymentCardReaderSession.PINToken.rawAttachmentValueRepresentation(PaymentCardReaderSession.PINToken)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PaymentCardReaderSession.PINToken) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PaymentCardReaderSession.PINToken) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ProximityReader.StoreAndForwardBatchDeletionToken.rawAttachmentValueRepresentation(StoreAndForwardBatchDeletionToken)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (StoreAndForwardBatchDeletionToken) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (StoreAndForwardBatchDeletionToken) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ProximityReader.VASReadResult.ReadEntry.Status.rawAttachmentValueRepresentation(VASReadResult.ReadEntry.Status)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VASReadResult.ReadEntry.Status) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VASReadResult.ReadEntry.Status) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
