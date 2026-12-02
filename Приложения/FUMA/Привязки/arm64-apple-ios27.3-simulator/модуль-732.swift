// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import WidgetKit

extension КаталогAPI {
    mutating func модуль732() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.ActivityFamily.rawAttachmentValueRepresentation(ActivityFamily)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ActivityFamily) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ActivityFamily) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("WidgetKit.WidgetFamily.rawAttachmentValueRepresentation(WidgetFamily)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (WidgetFamily) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (WidgetFamily) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
