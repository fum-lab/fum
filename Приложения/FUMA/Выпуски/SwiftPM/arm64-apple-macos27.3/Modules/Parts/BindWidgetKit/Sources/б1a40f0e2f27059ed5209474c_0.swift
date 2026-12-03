// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1a40f0e2f27059ed5209474c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.ActivityFamily.rawAttachmentValueRepresentation(ActivityFamily)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ActivityFamily) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ActivityFamily) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
