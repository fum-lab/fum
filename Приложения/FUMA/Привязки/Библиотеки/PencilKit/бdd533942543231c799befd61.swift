// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import PencilKit

extension КаталогAPI {
    mutating func бdd533942543231c799befd61() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PencilKit.PKContentVersion.rawAttachmentValueRepresentation(PKContentVersion)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PKContentVersion) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PKContentVersion) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("PencilKit.PKInkingTool.InkType.rawAttachmentValueRepresentation(PKInkingTool.InkType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PKInkingTool.InkType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PKInkingTool.InkType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
