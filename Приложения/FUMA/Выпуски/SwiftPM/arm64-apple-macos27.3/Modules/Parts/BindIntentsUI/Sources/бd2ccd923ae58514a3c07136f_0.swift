// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import IntentsUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd2ccd923ae58514a3c07136f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IntentsUI.INUIAddVoiceShortcutButtonStyle.rawAttachmentValueRepresentation(INUIAddVoiceShortcutButtonStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (INUIAddVoiceShortcutButtonStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (INUIAddVoiceShortcutButtonStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
