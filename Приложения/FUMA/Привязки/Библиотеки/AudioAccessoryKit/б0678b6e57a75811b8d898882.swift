// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AudioAccessoryKit
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func б0678b6e57a75811b8d898882() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioAccessoryKit.AccessoryControlDevice.Capabilities.rawAttachmentValueRepresentation(AccessoryControlDevice.Capabilities)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AccessoryControlDevice.Capabilities) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AccessoryControlDevice.Capabilities) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
