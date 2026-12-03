// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IntentsUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9d99c45d3aac5f8a7a540fab_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьИзменение("IntentsUI.INUIAddVoiceShortcutButton.style(INUIAddVoiceShortcutButton,INUIAddVoiceShortcutButtonStyle) set", "Void", "{ $0.style = $1 } as @MainActor @Sendable (inout INUIAddVoiceShortcutButton, INUIAddVoiceShortcutButtonStyle) -> Void", { $0.style = $1 } as @MainActor @Sendable (inout INUIAddVoiceShortcutButton, INUIAddVoiceShortcutButtonStyle) -> Void, главныйАктор: true)
    }
}
#endif
