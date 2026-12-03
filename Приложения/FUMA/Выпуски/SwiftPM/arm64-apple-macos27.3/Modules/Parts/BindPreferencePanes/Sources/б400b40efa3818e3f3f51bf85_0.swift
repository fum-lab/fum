// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import PreferencePanes

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б400b40efa3818e3f3f51bf85_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.rawAttachmentValueRepresentation(NSPreferencePaneUnselectReply)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (NSPreferencePaneUnselectReply) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (NSPreferencePaneUnselectReply) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
