// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import GroupActivities

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б92cd64b59b23102fa307d148_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GroupActivities.BroadcastOptions.rawAttachmentValueRepresentation(BroadcastOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (BroadcastOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (BroadcastOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
