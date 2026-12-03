// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import PDFKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc9df20becf8528bb675dc920_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PDFKit.PDFPrintScalingMode.rawAttachmentValueRepresentation(PDFPrintScalingMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PDFPrintScalingMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PDFPrintScalingMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
